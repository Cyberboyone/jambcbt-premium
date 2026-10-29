// Supabase Edge Function: redeem-activation
// Atomically validates activation codes and returns Ed25519-signed entitlements

import { createClient } from "npm:@supabase/supabase-js@2";
import * as ed25519 from "npm:@noble/ed25519@2.0.0";
import { sha512 } from "npm:@noble/hashes@1.3.3/sha512";

// Configure SHA-512 for noble-ed25519 v2 (noble v2 requires sha512Sync/sha512Async to be provided)
ed25519.etc.sha512Sync = (...m: Uint8Array[]) => sha512(ed25519.etc.concatBytes(...m));
ed25519.etc.sha512Async = (...m: Uint8Array[]) => Promise.resolve(ed25519.etc.sha512Sync(...m));

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// Helper: Convert hex string to Uint8Array
function hexToBytes(hex: string): Uint8Array {
  const cleanHex = hex.replace(/^0x/, "").trim();
  const bytes = new Uint8Array(cleanHex.length / 2);
  for (let i = 0; i < bytes.length; i++) {
    bytes[i] = parseInt(cleanHex.substr(i * 2, 2), 16);
  }
  return bytes;
}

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

Deno.serve(async (req) => {
  // Handle CORS preflight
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
    const body = await req.json();
    const rawCode = (body.code || "").toString().trim().toUpperCase();
    const installationId = (body.installation_id || "").toString().trim();

    // 1. Validate inputs
    if (!rawCode || rawCode.length < 8) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "invalid_code_format",
          message: "Please enter a valid activation code (e.g., JAMB-PREM-XXXX-XXXX).",
        }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    if (!installationId || installationId.length < 10) {
      return new Response(
        JSON.stringify({
          success: false,
          error: "missing_installation_id",
          message: "Device installation identifier is missing or invalid.",
        }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 2. Hash code with SHA-256
    const codeHash = await sha256Hex(rawCode);

    // 3. Connect to Supabase using server environment credentials
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const privateKeyHex = Deno.env.get("ENTITLEMENT_PRIVATE_KEY_HEX") ?? "";

    if (!supabaseUrl || !supabaseServiceKey) {
      console.error("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY");
      return new Response(
        JSON.stringify({
          success: false,
          error: "server_misconfiguration",
          message: "Server environment is not properly configured. Please contact administrator.",
        }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // Get client IP for rate limiting
    const clientIp =
      req.headers.get("x-forwarded-for")?.split(",")[0].trim() ||
      req.headers.get("cf-connecting-ip") ||
      "unknown";

    // 4. Call Postgres Atomic Redemption RPC
    const { data: result, error: rpcError } = await supabase.rpc("redeem_activation", {
      p_code_hash: codeHash,
      p_installation_id: installationId,
      p_client_ip: clientIp,
    });

    if (rpcError) {
      console.error("Database RPC error:", rpcError);
      return new Response(
        JSON.stringify({
          success: false,
          error: "database_error",
          message: "Failed to process redemption. Please try again shortly.",
        }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    if (!result || !result.success) {
      return new Response(
        JSON.stringify({
          success: false,
          error: result?.error || "redemption_failed",
          message: result?.message || "Invalid or ineligible activation code.",
        }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 5. Build canonical Entitlement Payload
    const issuedAt = Math.floor(Date.now() / 1000);
    const entitlementPayload = {
      product_id: "jamb_cbt_premium",
      entitlement_type: "lifetime",
      activation_id: result.activation_id,
      installation_id: result.installation_id,
      issued_at: issuedAt,
      v: 1,
    };

    // Serialize canonically for deterministic signature verification
    const payloadCanonicalJson = JSON.stringify(entitlementPayload);
    const payloadBytes = new TextEncoder().encode(payloadCanonicalJson);

    // 6. Sign entitlement with Ed25519 private key
    if (!privateKeyHex || privateKeyHex.length < 64) {
      console.error("ENTITLEMENT_PRIVATE_KEY_HEX is missing or invalid in server secrets!");
      return new Response(
        JSON.stringify({
          success: false,
          error: "server_misconfiguration",
          message: "Server cryptographic key is not configured. Please contact administrator.",
        }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const privKeyBytes = hexToBytes(privateKeyHex.slice(0, 64));
    const sigBytes = await ed25519.sign(payloadBytes, privKeyBytes);
    const signatureHex = bytesToHex(sigBytes);

    return new Response(
      JSON.stringify({
        success: true,
        is_reissue: result.is_reissue ?? false,
        entitlement: entitlementPayload,
        signature: signatureHex,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    console.error("Unhandled error:", err);
    return new Response(
      JSON.stringify({
        success: false,
        error: "server_error",
        message: err?.message || "An unexpected error occurred while processing activation.",
        detail: String(err),
      }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
