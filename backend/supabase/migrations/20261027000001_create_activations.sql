-- JAMB CBT PREMIUM DIRECT EDITION: ACTIVATION & ENTITLEMENT SCHEMA
-- Migration: 20261027000001_create_activations.sql

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Activations Table
CREATE TABLE IF NOT EXISTS public.activations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code_hash TEXT NOT NULL UNIQUE,
    status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available', 'sold', 'redeemed', 'revoked')),
    sale_ref TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    sold_at TIMESTAMPTZ,
    redeemed_at TIMESTAMPTZ,
    installation_id TEXT,
    reset_count INT NOT NULL DEFAULT 0,
    last_reset_at TIMESTAMPTZ,
    last_reset_reason TEXT
);

-- Indexes for lightning fast lookups & concurrency locking
CREATE INDEX IF NOT EXISTS idx_activations_code_hash ON public.activations(code_hash);
CREATE INDEX IF NOT EXISTS idx_activations_status ON public.activations(status);
CREATE INDEX IF NOT EXISTS idx_activations_installation_id ON public.activations(installation_id);

-- 2. Audit Trail Table
CREATE TABLE IF NOT EXISTS public.activation_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    activation_id UUID REFERENCES public.activations(id) ON DELETE CASCADE,
    action TEXT NOT NULL, -- 'created', 'marked_sold', 'redeemed', 'reissued', 'reset_device', 'revoked'
    installation_id TEXT,
    client_ip TEXT,
    details JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_activation_logs_activation_id ON public.activation_logs(activation_id);

-- 3. Rate Limiting Table (to prevent brute-force code guessing)
CREATE TABLE IF NOT EXISTS public.activation_rate_limits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_ip TEXT NOT NULL,
    attempted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    success BOOLEAN NOT NULL DEFAULT false
);

CREATE INDEX IF NOT EXISTS idx_rate_limits_ip_time ON public.activation_rate_limits(client_ip, attempted_at);

-- 4. Enable Row Level Security (RLS)
ALTER TABLE public.activations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activation_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activation_rate_limits ENABLE ROW LEVEL SECURITY;

-- Deny all unauthenticated/anonymous access to tables directly.
-- Public clients cannot SELECT, INSERT, UPDATE, or DELETE any code records directly.
-- Edge Functions with service_role bypass RLS safely.
CREATE POLICY "Deny public select on activations" ON public.activations FOR SELECT TO anon USING (false);
CREATE POLICY "Deny public insert on activations" ON public.activations FOR INSERT TO anon WITH CHECK (false);
CREATE POLICY "Deny public update on activations" ON public.activations FOR UPDATE TO anon USING (false);
CREATE POLICY "Deny public delete on activations" ON public.activations FOR DELETE TO anon USING (false);

CREATE POLICY "Deny public select on logs" ON public.activation_logs FOR SELECT TO anon USING (false);
CREATE POLICY "Deny public insert on logs" ON public.activation_logs FOR INSERT TO anon WITH CHECK (false);

-- 5. Atomic Redemption Stored Function (SECURITY DEFINER)
-- Ensures concurrency-safe redemption with row-level locks
CREATE OR REPLACE FUNCTION public.redeem_activation(
    p_code_hash TEXT,
    p_installation_id TEXT,
    p_client_ip TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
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
    IF p_client_ip IS NOT NULL THEN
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
        IF p_client_ip IS NOT NULL THEN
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
            IF p_client_ip IS NOT NULL THEN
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

        IF p_client_ip IS NOT NULL THEN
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
