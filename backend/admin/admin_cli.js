/**
 * JAMB CBT Premium Direct Edition — Administrator CLI
 * 
 * Usage:
 *   node admin_cli.js generate [count] [batch_note]
 *   node admin_cli.js sell <CODE> [buyer_name_or_phone]
 *   node admin_cli.js list [status]
 *   node admin_cli.js reset <CODE> [reason]
 *   node admin_cli.js revoke <CODE> [reason]
 *   node admin_cli.js audit [limit]
 * 
 * Requirements:
 *   Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in .env or environment
 */

const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

// Try loading environment from .env file if present
function loadEnv() {
  const envPath = path.resolve(__dirname, '../../.env');
  if (fs.existsSync(envPath)) {
    const lines = fs.readFileSync(envPath, 'utf8').split('\n');
    for (const line of lines) {
      const match = line.match(/^\s*([\w.-]+)\s*=\s*(.*)?\s*$/);
      if (match) {
        const key = match[1];
        let val = match[2] || '';
        val = val.trim().replace(/^['"]|['"]$/g, '');
        if (!process.env[key]) process.env[key] = val;
      }
    }
  }
}
loadEnv();

const SUPABASE_URL = process.env.SUPABASE_URL || '';
const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY || '';

if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error('\x1b[31m[ERROR]\x1b[0m SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY is not set.');
  console.error('Please configure your credentials in .env or set environment variables before running admin commands.');
  process.exit(1);
}

// Helper: HTTP request using native fetch
async function supabaseRequest(endpoint, options = {}) {
  const url = `${SUPABASE_URL}/rest/v1/${endpoint}`;
  const headers = {
    'apikey': SUPABASE_SERVICE_ROLE_KEY,
    'Authorization': `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`,
    'Content-Type': 'application/json',
    'Prefer': options.prefer || 'return=representation',
    ...(options.headers || {}),
  };

  const response = await fetch(url, {
    method: options.method || 'GET',
    headers,
    body: options.body ? JSON.stringify(options.body) : undefined,
  });

  if (!response.ok) {
    const text = await response.text();
    throw new Error(`Supabase request failed (${response.status}): ${text}`);
  }

  const text = await response.text();
  return text ? JSON.parse(text) : null;
}

// Generate secure human-readable activation code: JAMB-PREM-XXXX-XXXX
function generateSecureCode() {
  const charset = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ'; // Excludes 0, 1, I, O to avoid confusion
  function randomChars(len) {
    const bytes = crypto.randomBytes(len);
    let str = '';
    for (let i = 0; i < len; i++) {
      str += charset[bytes[i] % charset.length];
    }
    return str;
  }
  return `JAMB-PREM-${randomChars(4)}-${randomChars(4)}`;
}

function hashCode(code) {
  const normalized = code.trim().toUpperCase();
  return crypto.createHash('sha256').update(normalized).digest('hex');
}

// COMMAND 1: Generate batch or single codes
async function cmdGenerate(count = 1, note = 'Batch generation') {
  const num = parseInt(count, 10) || 1;
  console.log(`\nGenerating ${num} activation code(s)...`);

  const generatedList = [];
  const dbRecords = [];

  for (let i = 0; i < num; i++) {
    const code = generateSecureCode();
    const hash = hashCode(code);
    generatedList.push(code);
    dbRecords.push({
      code_hash: hash,
      sale_ref: note,
    });
  }

  try {
    const result = await supabaseRequest('rpc/admin_insert_codes', {
      method: 'POST',
      body: {
        p_admin_user_id: '00000000-0000-0000-0000-000000000000', // CLI service role identifier
        p_codes: dbRecords,
        p_batch_note: note,
      },
    });

    console.log(`\x1b[32m[SUCCESS]\x1b[0m Successfully inserted ${result.count || num} code(s) into database with status 'available'.\n`);
    console.log('--- GENERATED CODES (Save and deliver only upon ₦1,000 payment confirmation) ---');
    generatedList.forEach((c, idx) => {
      console.log(`${(idx + 1).toString().padStart(2, ' ')}. ${c}`);
    });
    console.log('--------------------------------------------------------------------------------\n');

    // Also write to a local log file for convenient admin reference (git-ignored)
    const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
    const outFile = path.resolve(__dirname, `generated_codes_${timestamp}.txt`);
    fs.writeFileSync(outFile, generatedList.join('\n'), 'utf8');
    console.log(`Plaintext codes saved to: ${outFile} (kept locally, ignored by git)`);
  } catch (err) {
    console.error('\x1b[31m[ERROR]\x1b[0m Failed to save codes:', err.message);
  }
}

// COMMAND 2: Mark code as sold
async function cmdSell(code, buyerNote = 'Confirmed ₦1000 payment') {
  if (!code) {
    console.error('Usage: node admin_cli.js sell <CODE> [buyer_name_or_phone]');
    return;
  }
  const hash = hashCode(code);
  console.log(`\nMarking code ${code.toUpperCase()} as SOLD...`);

  try {
    const records = await supabaseRequest(`activations?code_hash=eq.${hash}&select=id,status`);
    if (!records || records.length === 0) {
      console.error('\x1b[31m[ERROR]\x1b[0m Code not found in database. Make sure you generated it first.');
      return;
    }

    const rec = records[0];
    const result = await supabaseRequest('rpc/admin_mark_code_sold', {
      method: 'POST',
      body: {
        p_admin_user_id: '00000000-0000-0000-0000-000000000000',
        p_activation_id: rec.id,
        p_buyer_ref: buyerNote,
      },
    });

    if (!result || !result.success) {
      console.error('\x1b[31m[ERROR]\x1b[0m ' + (result?.message || 'Failed to mark sold.'));
      return;
    }

    console.log(`\x1b[32m[SUCCESS]\x1b[0m Code ${code.toUpperCase()} is now SOLD and eligible for student activation!`);
    console.log(`Customer Reference: ${buyerNote}`);
    console.log('\nYou can now send the student this code via WhatsApp:');
    console.log(`>>> ${code.toUpperCase()} <<<\n`);
  } catch (err) {
    console.error('\x1b[31m[ERROR]\x1b[0m Failed to mark as sold:', err.message);
  }
}

// COMMAND 3: List codes
async function cmdList(filterStatus) {
  console.log(`\nFetching codes ${filterStatus ? `with status '${filterStatus}'` : ''}...`);

  try {
    const records = await supabaseRequest('rpc/admin_list_codes', {
      method: 'POST',
      body: {
        p_status: filterStatus ? filterStatus.toLowerCase() : null,
        p_search: null,
        p_limit: 50,
        p_offset: 0,
      },
    });

    if (!records || records.length === 0) {
      console.log('No activation codes found.');
      return;
    }

    console.log('\nID                                   | STATUS    | SOLD AT             | REDEEMED AT         | RESETS | SALE REF / BUYER');
    console.log('-------------------------------------------------------------------------------------------------------------------------');
    for (const r of records) {
      const id = r.id;
      const status = r.status.padEnd(9, ' ');
      const sold = (r.sold_at ? new Date(r.sold_at).toLocaleString() : '-').padEnd(19, ' ');
      const red = (r.redeemed_at ? new Date(r.redeemed_at).toLocaleString() : '-').padEnd(19, ' ');
      const resets = (r.reset_count || 0).toString().padEnd(6, ' ');
      const ref = r.sale_ref || '-';
      console.log(`${id} | ${status} | ${sold} | ${red} | ${resets} | ${ref}`);
    }
    console.log('-------------------------------------------------------------------------------------------------------------------------\n');
  } catch (err) {
    console.error('\x1b[31m[ERROR]\x1b[0m Failed to list codes:', err.message);
  }
}

// COMMAND 4: Reset device binding for legitimate phone change
async function cmdReset(code, reason = 'Customer changed device') {
  if (!code) {
    console.error('Usage: node admin_cli.js reset <CODE> [reason]');
    return;
  }
  const hash = hashCode(code);
  console.log(`\nResetting device binding for code ${code.toUpperCase()}...`);

  try {
    const records = await supabaseRequest(`activations?code_hash=eq.${hash}&select=id`);
    if (!records || records.length === 0) {
      console.error('\x1b[31m[ERROR]\x1b[0m Code not found.');
      return;
    }

    const rec = records[0];
    const result = await supabaseRequest('rpc/admin_reset_device_binding', {
      method: 'POST',
      body: {
        p_admin_user_id: '00000000-0000-0000-0000-000000000000',
        p_activation_id: rec.id,
        p_reason: reason,
      },
    });

    if (!result || !result.success) {
      console.error('\x1b[31m[ERROR]\x1b[0m ' + (result?.message || 'Failed to reset device binding.'));
      return;
    }

    console.log(`\x1b[32m[SUCCESS]\x1b[0m Device binding reset successfully.`);
    console.log(`Code ${code.toUpperCase()} can now be activated on the customer's new phone.`);
    console.log(`Total resets on this code: ${result.reset_count}\n`);
  } catch (err) {
    console.error('\x1b[31m[ERROR]\x1b[0m Failed to reset code:', err.message);
  }
}

// COMMAND 5: Revoke code
async function cmdRevoke(code, reason = 'Revoked by administrator') {
  if (!code) {
    console.error('Usage: node admin_cli.js revoke <CODE> [reason]');
    return;
  }
  const hash = hashCode(code);
  console.log(`\nRevoking code ${code.toUpperCase()}...`);

  try {
    const records = await supabaseRequest(`activations?code_hash=eq.${hash}&select=id`);
    if (!records || records.length === 0) {
      console.error('\x1b[31m[ERROR]\x1b[0m Code not found.');
      return;
    }

    const rec = records[0];
    const result = await supabaseRequest('rpc/admin_revoke_code', {
      method: 'POST',
      body: {
        p_admin_user_id: '00000000-0000-0000-0000-000000000000',
        p_activation_id: rec.id,
        p_reason: reason,
      },
    });

    if (!result || !result.success) {
      console.error('\x1b[31m[ERROR]\x1b[0m ' + (result?.message || 'Failed to revoke code.'));
      return;
    }

    console.log(`\x1b[32m[SUCCESS]\x1b[0m Code ${code.toUpperCase()} has been REVOKED and can no longer be used.\n`);
  } catch (err) {
    console.error('\x1b[31m[ERROR]\x1b[0m Failed to revoke code:', err.message);
  }
}

// CLI Dispatcher
const [,, cmd, arg1, arg2] = process.argv;

switch ((cmd || '').toLowerCase()) {
  case 'generate':
  case 'gen':
    cmdGenerate(arg1, arg2);
    break;
  case 'sell':
    cmdSell(arg1, arg2);
    break;
  case 'list':
  case 'ls':
    cmdList(arg1);
    break;
  case 'reset':
    cmdReset(arg1, arg2);
    break;
  case 'revoke':
    cmdRevoke(arg1, arg2);
    break;
  default:
    console.log(`
JAMB CBT Premium Direct Edition — Admin CLI
============================================
Commands:
  node admin_cli.js generate [count] [note]     Generate 1 or batch of codes
  node admin_cli.js sell <CODE> [buyer_name]    Mark code sold after ₦1,000 transfer
  node admin_cli.js list [status]               List recent codes (available/sold/redeemed)
  node admin_cli.js reset <CODE> [reason]       Reset device binding for phone change
  node admin_cli.js revoke <CODE> [reason]      Revoke a code permanently
    `);
}
