-- ══════════════════════════════════════════════════════════════════════════════
-- JAMB CBT PREMIUM DIRECT EDITION: SECURITY HARDENING & ADMIN ROLES MIGRATION
-- Migration: 20261028000001_security_hardening_and_admin_roles.sql
-- ══════════════════════════════════════════════════════════════════════════════

-- 1. Create Protected Admin Allowlist Table
-- Stores user IDs from Supabase Auth (auth.users) who have administrator access.
-- Ordinary users and students CANNOT self-register as administrators.
CREATE TABLE IF NOT EXISTS public.admin_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_admin_users_user_id UNIQUE (user_id)
);

ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;

-- Deny all client-side direct access to admin_users table
CREATE POLICY "Deny anon access on admin_users" ON public.admin_users
    FOR ALL TO anon USING (false) WITH CHECK (false);
CREATE POLICY "Deny authenticated access on admin_users" ON public.admin_users
    FOR ALL TO authenticated USING (false) WITH CHECK (false);

-- Revoke all direct permissions from anon and authenticated
REVOKE ALL ON TABLE public.admin_users FROM anon, authenticated, public;
GRANT ALL ON TABLE public.admin_users TO service_role;

-- 2. Administrator Verification Helper Function
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public, pg_temp
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.admin_users
        WHERE user_id = auth.uid()
    );
$$;

REVOKE EXECUTE ON FUNCTION public.is_admin() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_admin() TO authenticated, service_role;

-- 3. Hardening Row Level Security & Table Permissions on Existing Tables
-- Deny authenticated client queries on activation tables to prevent any unauthorized reads
DROP POLICY IF EXISTS "Deny authenticated select on activations" ON public.activations;
CREATE POLICY "Deny authenticated select on activations" ON public.activations FOR SELECT TO authenticated USING (false);
DROP POLICY IF EXISTS "Deny authenticated insert on activations" ON public.activations;
CREATE POLICY "Deny authenticated insert on activations" ON public.activations FOR INSERT TO authenticated WITH CHECK (false);
DROP POLICY IF EXISTS "Deny authenticated update on activations" ON public.activations;
CREATE POLICY "Deny authenticated update on activations" ON public.activations FOR UPDATE TO authenticated USING (false);
DROP POLICY IF EXISTS "Deny authenticated delete on activations" ON public.activations;
CREATE POLICY "Deny authenticated delete on activations" ON public.activations FOR DELETE TO authenticated USING (false);

DROP POLICY IF EXISTS "Deny authenticated select on logs" ON public.activation_logs;
CREATE POLICY "Deny authenticated select on logs" ON public.activation_logs FOR SELECT TO authenticated USING (false);
DROP POLICY IF EXISTS "Deny authenticated insert on logs" ON public.activation_logs;
CREATE POLICY "Deny authenticated insert on logs" ON public.activation_logs FOR INSERT TO authenticated WITH CHECK (false);

DROP POLICY IF EXISTS "Deny anon select on rate_limits" ON public.activation_rate_limits;
CREATE POLICY "Deny anon select on rate_limits" ON public.activation_rate_limits FOR SELECT TO anon USING (false);
DROP POLICY IF EXISTS "Deny authenticated select on rate_limits" ON public.activation_rate_limits;
CREATE POLICY "Deny authenticated select on rate_limits" ON public.activation_rate_limits FOR SELECT TO authenticated USING (false);

-- Explicitly revoke table privileges from untrusted roles
REVOKE ALL ON TABLE public.activations FROM anon, authenticated, public;
REVOKE ALL ON TABLE public.activation_logs FROM anon, authenticated, public;
REVOKE ALL ON TABLE public.activation_rate_limits FROM anon, authenticated, public;

-- Grant full control only to service_role (used by secure Edge Functions)
GRANT ALL ON TABLE public.activations TO service_role;
GRANT ALL ON TABLE public.activation_logs TO service_role;
GRANT ALL ON TABLE public.activation_rate_limits TO service_role;

-- 4. Hardened Atomic Redemption Stored Function
-- Sets fixed safe search_path = public, pg_temp to prevent search_path injection.
-- Restricts execution strictly to service_role (called only by redeem-activation Edge Function).
CREATE OR REPLACE FUNCTION public.redeem_activation(
    p_code_hash TEXT,
    p_installation_id TEXT,
    p_client_ip TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_rec public.activations%ROWTYPE;
    v_recent_attempts INT;
BEGIN
    -- Input sanitization
    IF p_code_hash IS NULL OR length(trim(p_code_hash)) < 32 THEN
        RETURN jsonb_build_object('success', false, 'error', 'invalid_input', 'message', 'Invalid code format provided.');
    END IF;

    IF p_installation_id IS NULL OR length(trim(p_installation_id)) < 8 THEN
        RETURN jsonb_build_object('success', false, 'error', 'invalid_installation', 'message', 'Invalid device installation identifier.');
    END IF;

    -- Rate limit check: Max 10 failed attempts per IP per 15 minutes
    IF p_client_ip IS NOT NULL AND p_client_ip <> 'unknown' THEN
        SELECT COUNT(*) INTO v_recent_attempts
        FROM public.activation_rate_limits
        WHERE client_ip = p_client_ip
          AND success = false
          AND attempted_at > now() - INTERVAL '15 minutes';

        IF v_recent_attempts >= 10 THEN
            RETURN jsonb_build_object(
                'success', false,
                'error', 'rate_limited',
                'message', 'Too many attempts from this connection. Please wait 15 minutes before trying again.'
            );
        END IF;
    END IF;

    -- Lock the matching row to prevent race conditions (atomic concurrency)
    SELECT * INTO v_rec
    FROM public.activations
    WHERE code_hash = p_code_hash
    FOR UPDATE;

    -- 1. Code not found
    IF NOT FOUND THEN
        IF p_client_ip IS NOT NULL AND p_client_ip <> 'unknown' THEN
            INSERT INTO public.activation_rate_limits (client_ip, success) VALUES (p_client_ip, false);
        END IF;
        RETURN jsonb_build_object('success', false, 'error', 'not_found', 'message', 'Activation code not found. Please verify your code and try again.');
    END IF;

    -- 2. Code revoked
    IF v_rec.status = 'revoked' THEN
        RETURN jsonb_build_object('success', false, 'error', 'revoked', 'message', 'This activation code has been revoked. Please contact WhatsApp support.');
    END IF;

    -- 3. Code not yet marked sold by administrator
    IF v_rec.status = 'available' THEN
        RETURN jsonb_build_object('success', false, 'error', 'unsold', 'message', 'This code has not been marked as paid yet. Please confirm your transfer with support on WhatsApp.');
    END IF;

    -- 4. Code already redeemed
    IF v_rec.status = 'redeemed' THEN
        -- Case 4a: Same installation retrying (network interruption recovery / reinstall)
        IF v_rec.installation_id = p_installation_id THEN
            INSERT INTO public.activation_logs (activation_id, action, installation_id, client_ip, details)
            VALUES (v_rec.id, 'reissued', p_installation_id, p_client_ip, jsonb_build_object('note', 'Reissued entitlement to same installation'));

            RETURN jsonb_build_object(
                'success', true,
                'activation_id', v_rec.id,
                'installation_id', v_rec.installation_id,
                'redeemed_at', v_rec.redeemed_at,
                'is_reissue', true
            );
        ELSE
            -- Case 4b: Different device trying to use the same code
            IF p_client_ip IS NOT NULL AND p_client_ip <> 'unknown' THEN
                INSERT INTO public.activation_rate_limits (client_ip, success) VALUES (p_client_ip, false);
            END IF;
            RETURN jsonb_build_object(
                'success', false,
                'error', 'already_bound_other_device',
                'message', 'This code has already been redeemed on another phone. Each code works on only 1 device. If you changed phones, message WhatsApp support to reset your activation.'
            );
        END IF;
    END IF;

    -- 5. Code is sold and available for first-time redemption
    IF v_rec.status = 'sold' THEN
        UPDATE public.activations
        SET status = 'redeemed',
            installation_id = p_installation_id,
            redeemed_at = now()
        WHERE id = v_rec.id;

        INSERT INTO public.activation_logs (activation_id, action, installation_id, client_ip, details)
        VALUES (v_rec.id, 'redeemed', p_installation_id, p_client_ip, jsonb_build_object('note', 'First-time successful redemption'));

        IF p_client_ip IS NOT NULL AND p_client_ip <> 'unknown' THEN
            INSERT INTO public.activation_rate_limits (client_ip, success) VALUES (p_client_ip, true);
        END IF;

        RETURN jsonb_build_object(
            'success', true,
            'activation_id', v_rec.id,
            'installation_id', p_installation_id,
            'redeemed_at', now(),
            'is_reissue', false
        );
    END IF;

    RETURN jsonb_build_object('success', false, 'error', 'unknown_status', 'message', 'Invalid code status.');
END;
$$;

-- Revoke execute from all public and client roles
REVOKE EXECUTE ON FUNCTION public.redeem_activation(TEXT, TEXT, TEXT) FROM PUBLIC, anon, authenticated;
-- Grant execute strictly to service_role (invoked via redeem-activation Edge Function)
GRANT EXECUTE ON FUNCTION public.redeem_activation(TEXT, TEXT, TEXT) TO service_role;

-- ══════════════════════════════════════════════════════════════════════════════
-- 5. Privileged Administrative Backend Functions
-- Used exclusively by the authenticated admin-api Edge Function.
-- ══════════════════════════════════════════════════════════════════════════════

-- Admin Function: Insert Generated Code Batch
CREATE OR REPLACE FUNCTION public.admin_insert_codes(
    p_admin_user_id UUID,
    p_codes JSONB, -- Array of objects: [{"code_hash": "...", "sale_ref": "..."}]
    p_batch_note TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_item JSONB;
    v_inserted_count INT := 0;
    v_new_id UUID;
BEGIN
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_codes)
    LOOP
        INSERT INTO public.activations (code_hash, status, sale_ref)
        VALUES (
            v_item->>'code_hash',
            'available',
            COALESCE(v_item->>'sale_ref', p_batch_note)
        )
        RETURNING id INTO v_new_id;

        INSERT INTO public.activation_logs (activation_id, action, details)
        VALUES (
            v_new_id,
            'created',
            jsonb_build_object(
                'admin_user_id', p_admin_user_id,
                'batch_note', p_batch_note
            )
        );

        v_inserted_count := v_inserted_count + 1;
    END LOOP;

    RETURN jsonb_build_object('success', true, 'count', v_inserted_count);
END;
$$;

-- Admin Function: Mark Code Sold
CREATE OR REPLACE FUNCTION public.admin_mark_code_sold(
    p_admin_user_id UUID,
    p_activation_id UUID,
    p_buyer_ref TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_rec public.activations%ROWTYPE;
BEGIN
    SELECT * INTO v_rec FROM public.activations WHERE id = p_activation_id FOR UPDATE;
    IF NOT FOUND THEN
        RETURN jsonb_build_object('success', false, 'error', 'not_found', 'message', 'Activation record not found.');
    END IF;

    IF v_rec.status <> 'available' THEN
        RETURN jsonb_build_object('success', false, 'error', 'invalid_state', 'message', 'Only available codes can be marked as sold.');
    END IF;

    UPDATE public.activations
    SET status = 'sold',
        sold_at = now(),
        sale_ref = COALESCE(p_buyer_ref, sale_ref)
    WHERE id = p_activation_id;

    INSERT INTO public.activation_logs (activation_id, action, details)
    VALUES (
        p_activation_id,
        'marked_sold',
        jsonb_build_object(
            'admin_user_id', p_admin_user_id,
            'buyer_ref', p_buyer_ref
        )
    );

    RETURN jsonb_build_object('success', true, 'message', 'Code marked as sold.');
END;
$$;

-- Admin Function: Reset Device Binding
CREATE OR REPLACE FUNCTION public.admin_reset_device_binding(
    p_admin_user_id UUID,
    p_activation_id UUID,
    p_reason TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_rec public.activations%ROWTYPE;
    v_prev_device TEXT;
    v_new_count INT;
BEGIN
    IF p_reason IS NULL OR length(trim(p_reason)) < 3 THEN
        RETURN jsonb_build_object('success', false, 'error', 'missing_reason', 'message', 'A valid reason is required for device resets.');
    END IF;

    SELECT * INTO v_rec FROM public.activations WHERE id = p_activation_id FOR UPDATE;
    IF NOT FOUND THEN
        RETURN jsonb_build_object('success', false, 'error', 'not_found', 'message', 'Activation record not found.');
    END IF;

    v_prev_device := v_rec.installation_id;
    v_new_count := v_rec.reset_count + 1;

    UPDATE public.activations
    SET status = 'sold',
        installation_id = NULL,
        reset_count = v_new_count,
        last_reset_at = now(),
        last_reset_reason = p_reason
    WHERE id = p_activation_id;

    INSERT INTO public.activation_logs (activation_id, action, installation_id, details)
    VALUES (
        p_activation_id,
        'reset_device',
        v_prev_device,
        jsonb_build_object(
            'admin_user_id', p_admin_user_id,
            'reason', p_reason,
            'previous_device', v_prev_device,
            'new_reset_count', v_new_count
        )
    );

    RETURN jsonb_build_object('success', true, 'message', 'Device binding reset successfully.', 'reset_count', v_new_count);
END;
$$;

-- Admin Function: Revoke Code
CREATE OR REPLACE FUNCTION public.admin_revoke_code(
    p_admin_user_id UUID,
    p_activation_id UUID,
    p_reason TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
    UPDATE public.activations
    SET status = 'revoked',
        last_reset_reason = 'REVOKED: ' || COALESCE(p_reason, 'No reason specified')
    WHERE id = p_activation_id;

    IF NOT FOUND THEN
        RETURN jsonb_build_object('success', false, 'error', 'not_found', 'message', 'Activation record not found.');
    END IF;

    INSERT INTO public.activation_logs (activation_id, action, details)
    VALUES (
        p_activation_id,
        'revoked',
        jsonb_build_object(
            'admin_user_id', p_admin_user_id,
            'reason', p_reason
        )
    );

    RETURN jsonb_build_object('success', true, 'message', 'Code revoked successfully.');
END;
$$;

-- Admin Function: Dashboard Summary Stats
CREATE OR REPLACE FUNCTION public.admin_get_stats()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_total INT;
    v_available INT;
    v_sold INT;
    v_redeemed INT;
    v_revoked INT;
BEGIN
    SELECT COUNT(*) INTO v_total FROM public.activations;
    SELECT COUNT(*) INTO v_available FROM public.activations WHERE status = 'available';
    SELECT COUNT(*) INTO v_sold FROM public.activations WHERE status = 'sold';
    SELECT COUNT(*) INTO v_redeemed FROM public.activations WHERE status = 'redeemed';
    SELECT COUNT(*) INTO v_revoked FROM public.activations WHERE status = 'revoked';

    RETURN jsonb_build_object(
        'total', v_total,
        'available', v_available,
        'sold', v_sold,
        'redeemed', v_redeemed,
        'revoked', v_revoked
    );
END;
$$;

-- Admin Function: List Codes with Filtering & Pagination
CREATE OR REPLACE FUNCTION public.admin_list_codes(
    p_status TEXT DEFAULT NULL,
    p_search TEXT DEFAULT NULL,
    p_limit INT DEFAULT 50,
    p_offset INT DEFAULT 0
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_result JSONB;
BEGIN
    SELECT COALESCE(jsonb_agg(sub), '[]'::jsonb) INTO v_result
    FROM (
        SELECT
            id,
            status,
            sale_ref,
            created_at,
            sold_at,
            redeemed_at,
            reset_count,
            last_reset_at,
            last_reset_reason,
            CASE
                WHEN installation_id IS NOT NULL AND length(installation_id) > 12
                THEN substring(installation_id FROM 1 FOR 8) || '...' || substring(installation_id FROM length(installation_id)-3)
                ELSE installation_id
            END AS installation_id_masked
        FROM public.activations
        WHERE (p_status IS NULL OR p_status = '' OR status = p_status)
          AND (p_search IS NULL OR p_search = '' OR sale_ref ILIKE '%' || p_search || '%')
        ORDER BY created_at DESC
        LIMIT LEAST(p_limit, 100)
        OFFSET GREATEST(p_offset, 0)
    ) sub;

    RETURN v_result;
END;
$$;

-- Admin Function: Audit Trail Records
CREATE OR REPLACE FUNCTION public.admin_get_logs(
    p_activation_id UUID DEFAULT NULL,
    p_limit INT DEFAULT 50
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_result JSONB;
BEGIN
    SELECT COALESCE(jsonb_agg(sub), '[]'::jsonb) INTO v_result
    FROM (
        SELECT
            l.id,
            l.activation_id,
            l.action,
            l.details,
            l.created_at,
            CASE
                WHEN l.installation_id IS NOT NULL AND length(l.installation_id) > 12
                THEN substring(l.installation_id FROM 1 FOR 8) || '...'
                ELSE l.installation_id
            END AS installation_id_masked
        FROM public.activation_logs l
        WHERE (p_activation_id IS NULL OR l.activation_id = p_activation_id)
        ORDER BY l.created_at DESC
        LIMIT LEAST(p_limit, 100)
    ) sub;

    RETURN v_result;
END;
$$;

-- Revoke execution from public, anon, authenticated on all admin functions
REVOKE EXECUTE ON FUNCTION public.admin_insert_codes(UUID, JSONB, TEXT) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.admin_mark_code_sold(UUID, UUID, TEXT) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.admin_reset_device_binding(UUID, UUID, TEXT) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.admin_revoke_code(UUID, UUID, TEXT) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.admin_get_stats() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.admin_list_codes(TEXT, TEXT, INT, INT) FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.admin_get_logs(UUID, INT) FROM PUBLIC, anon, authenticated;

-- Grant execution strictly to service_role (the role used by admin Edge Functions)
GRANT EXECUTE ON FUNCTION public.admin_insert_codes(UUID, JSONB, TEXT) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_mark_code_sold(UUID, UUID, TEXT) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_reset_device_binding(UUID, UUID, TEXT) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_revoke_code(UUID, UUID, TEXT) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_stats() TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_list_codes(TEXT, TEXT, INT, INT) TO service_role;
GRANT EXECUTE ON FUNCTION public.admin_get_logs(UUID, INT) TO service_role;
