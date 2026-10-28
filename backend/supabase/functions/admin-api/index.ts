// Supabase Edge Function: admin-api
// Secure server-side administrative endpoints for JAMB CBT Premium Direct Edition.
// Enforces Supabase Auth session verification AND server-side admin role authorization.
// The browser NEVER receives or handles the service_role key or private signing key.

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// Helper: Convert Uint8Array to hex string
function bytesToHex(bytes: Uint8Array): string {
  return Array.from(bytes)
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

// Helper: SHA-256 hash string to hex
async function sha256Hex(message: string): Promise<string> {
  const msgUint8 = new TextEncoder().encode(message);
  const hashBuffer = await crypto.subtle.digest("SHA-256", msgUint8);
  return bytesToHex(new Uint8Array(hashBuffer));
}

// Helper: Generate secure human-readable activation code
function generateSecureCode(): string {
  const chars = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"; // Excludes ambiguous chars (0, 1, I, O)
  const bytes = new Uint8Array(8);
  crypto.getRandomValues(bytes);
  let c1 = "";
  let c2 = "";
  for (let i = 0; i < 4; i++) {
    c1 += chars[bytes[i] % chars.length];
  }
  for (let i = 4; i < 8; i++) {
    c2 += chars[bytes[i] % chars.length];
  }
  return `JAMB-PREM-${c1}-${c2}`;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ success: false, error: "method_not_allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    if (!supabaseUrl || !supabaseServiceKey) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "server_misconfiguration",
          message: "Server environment variables are not configured.",
        }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 1. Authenticate Caller using Supabase Auth JWT
    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace(/^Bearer\s+/i, "").trim();

    if (!token) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "unauthorized",
          message: "Authentication required. Please sign in with administrator credentials.",
        }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // Verify token using auth client
    const authClient = createClient(supabaseUrl, supabaseAnonKey);
    const { data: userData, error: authError } = await authClient.auth.getUser(token);

    if (authError || !userData?.user) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "invalid_token",
          message: "Session expired or invalid. Please sign in again.",
        }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const callerUser = userData.user;

    // 2. Authorize Caller: Check if user exists in public.admin_users
    // Uses service_role client strictly on server side
    const adminClient = createClient(supabaseUrl, supabaseServiceKey);
    const { data: adminRecord, error: adminCheckError } = await adminClient
      .from("admin_users")
      .select("id, email")
      .eq("user_id", callerUser.id)
      .maybeSingle();

    if (adminCheckError) {
      console.error("Admin check database error:", adminCheckError);
      return new Response(
        JSON.stringify({
          success: false,
          error: "authorization_check_failed",
          message: "Failed to verify administrator privileges.",
        }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    if (!adminRecord) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "forbidden",
          message: "Access denied. Your account is not authorized as an administrator.",
        }),
        { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 3. Dispatch Administrative Action
    const body = await req.json();
    const action = (body.action || "").toString().trim();

    switch (action) {
      // ── Action: Get Dashboard Stats ──────────────────────────────
      case "get_stats": {
        const { data, error } = await adminClient.rpc("admin_get_stats");
        if (error) throw error;
        return new Response(JSON.stringify({ success: true, stats: data }), {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }

      // ── Action: List Activation Codes ────────────────────────────
      case "list_codes": {
        const status = body.status ? body.status.toString().trim() : null;
        const search = body.search ? body.search.toString().trim() : null;
        const limit = parseInt(body.limit, 10) || 50;
        const offset = parseInt(body.offset, 10) || 0;

        const { data, error } = await adminClient.rpc("admin_list_codes", {
          p_status: status,
          p_search: search,
          p_limit: limit,
          p_offset: offset,
        });

        if (error) throw error;
        return new Response(JSON.stringify({ success: true, records: data }), {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }

      // ── Action: Generate Code Batch ──────────────────────────────
      case "generate_codes": {
        const count = Math.min(Math.max(parseInt(body.count, 10) || 1, 1), 100);
        const batchNote = (body.note || "Admin batch").toString().trim();

        const plaintextCodes: string[] = [];
        const codeRecords: { code_hash: string; sale_ref: string }[] = [];

        for (let i = 0; i < count; i++) {
          const code = generateSecureCode();
          const hash = await sha256Hex(code);
          plaintextCodes.push(code);
          codeRecords.push({ code_hash: hash, sale_ref: batchNote });
        }

        const { data, error } = await adminClient.rpc("admin_insert_codes", {
          p_admin_user_id: callerUser.id,
          p_codes: codeRecords,
          p_batch_note: batchNote,
        });

        if (error) throw error;

        // Return plaintext codes ONCE to the administrator for copying and delivery
        return new Response(
          JSON.stringify({
            success: true,
            count: data.count,
            codes: plaintextCodes,
            message: `Successfully generated ${count} code(s). Deliver only upon payment confirmation.`,
          }),
          { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
      }

      // ── Action: Mark Code Sold ───────────────────────────────────
      case "mark_sold": {
        const activationId = (body.activation_id || "").toString().trim();
        const buyerRef = (body.buyer_ref || "").toString().trim();

        if (!activationId) {
          return new Response(
            JSON.stringify({ success: false, message: "Activation record ID is required." }),
            { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
          );
        }

        const { data, error } = await adminClient.rpc("admin_mark_code_sold", {
          p_admin_user_id: callerUser.id,
          p_activation_id: activationId,
          p_buyer_ref: buyerRef || "Confirmed ₦1,000 transfer",
        });

        if (error) throw error;
        return new Response(JSON.stringify(data), {
          status: data.success ? 200 : 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }

      // ── Action: Reset Device Binding ─────────────────────────────
      case "reset_device": {
        const activationId = (body.activation_id || "").toString().trim();
        const reason = (body.reason || "").toString().trim();

        if (!activationId || !reason) {
          return new Response(
            JSON.stringify({
              success: false,
              message: "Activation ID and reset reason (e.g., student changed phone) are required.",
            }),
            { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
          );
        }

        const { data, error } = await adminClient.rpc("admin_reset_device_binding", {
          p_admin_user_id: callerUser.id,
          p_activation_id: activationId,
          p_reason: reason,
        });

        if (error) throw error;
        return new Response(JSON.stringify(data), {
          status: data.success ? 200 : 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }

      // ── Action: Revoke Code ──────────────────────────────────────
      case "revoke_code": {
        const activationId = (body.activation_id || "").toString().trim();
        const reason = (body.reason || "Revoked by admin").toString().trim();

        if (!activationId) {
          return new Response(
            JSON.stringify({ success: false, message: "Activation record ID is required." }),
            { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
          );
        }

        const { data, error } = await adminClient.rpc("admin_revoke_code", {
          p_admin_user_id: callerUser.id,
          p_activation_id: activationId,
          p_reason: reason,
        });

        if (error) throw error;
        return new Response(JSON.stringify(data), {
          status: data.success ? 200 : 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }

      // ── Action: Get Audit Logs ───────────────────────────────────
      case "get_logs": {
        const activationId = body.activation_id ? body.activation_id.toString().trim() : null;
        const limit = parseInt(body.limit, 10) || 50;

        const { data, error } = await adminClient.rpc("admin_get_logs", {
          p_activation_id: activationId,
          p_limit: limit,
        });

        if (error) throw error;
        return new Response(JSON.stringify({ success: true, logs: data }), {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }

      default:
        return new Response(
          JSON.stringify({ success: false, error: "unknown_action", message: `Unknown action: ${action}` }),
          { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
        );
    }
  } catch (err) {
    console.error("Admin API unhandled exception:", err);
    return new Response(
      JSON.stringify({
        success: false,
        error: "internal_error",
        message: err instanceof Error ? err.message : "An unexpected server error occurred.",
      }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
