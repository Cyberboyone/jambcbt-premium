# JAMB CBT Premium Direct Edition — Founder & Administrator Manual

Welcome to the **JAMB CBT Premium Direct Edition** repository. This edition is engineered specifically for direct sales to Nigerian UTME candidates outside Google Play distribution (via WhatsApp and direct APK sharing for ₦1,000 one-time payment).

---

## 1. Architecture Overview

```
                                  [ STUDENT PHONE ]
                          ┌───────────────────────────────┐
                          │     JAMB CBT Premium App      │
                          │   (com.nakudin.jambcbtpremium)│
                          │                               │
                          │ 100% Offline After Activation │
                          │ - 18 Syllabus Volumes (PDF)   │
                          │ - 11 JAMB Past Question Books │
                          │ - Top Post-UTME Papers (PDF)  │
                          │ - Unlimited CBT Exams & Mock  │
                          │ - Zero Ads                    │
                          └──────┬─────────────────▲──────┘
                                 │                 │
                1. Redeem Code   │                 │ 2. Ed25519-Signed
              + Installation ID  │                 │    Lifetime Entitlement
                                 ▼                 │
                    ┌──────────────────────────────┴┐
                    │     Supabase Edge Function    │
                    │       (redeem-activation)     │
                    └──────────────┬────────────────┘
                                   │ Atomic DB RPC
                                   ▼
                    ┌───────────────────────────────┐
                    │      PostgreSQL Database      │
                    │ - activations (hashed codes)  │
                    │ - activation_logs (audit)     │
                    │ - RLS Protected               │
                    └──────────────▲────────────────┘
                                   │ Service-Role API
                    ┌──────────────┴────────────────┐
                    │     Founder Admin Console     │
                    │ (admin_cli.js / dashboard.html)│
                    │ - Generate codes in batches   │
                    │ - Mark sold after ₦1000 pay   │
                    │ - Reset device binding        │
                    └───────────────────────────────┘
```

### Security Principles:
- **No Plaintext Codes on Server**: The database stores only SHA-256 hashes of activation codes.
- **Atomic Single-Device Redemption**: Database row-locking ensures a code can only be activated by one device. Retries from the same device re-issue the signed entitlement without consuming anything new.
- **Asymmetric Signature Verification (Ed25519)**: The server signs the entitlement using a private key (`ENTITLEMENT_PRIVATE_KEY_HEX`) kept in Supabase secrets. The app verifies the signature using the embedded public key (`AppConstants.entitlementPublicKeyHex`).
- **100% Offline Operation**: Once activated, the app stores the verified entitlement in encrypted local Hive storage. The app validates the signature and installation binding on every startup completely offline with zero internet required.

---

## 2. Prerequisites

1. **Flutter SDK**: 3.2.0 or newer (tested with Flutter 3.47.4 / Dart 3.13.3).
2. **Node.js** (v18+): For running the Admin CLI and keypair generator.
3. **Supabase Account**: Free tier at [supabase.com](https://supabase.com).
4. **Supabase CLI** (optional, or use the Supabase web dashboard).
5. **Android Studio / Android SDK**: For compiling the release APK.

---

## 3. Creating a Supabase Project

1. Log in to [supabase.com](https://supabase.com) and click **New project**.
2. Name the project `jamb-cbt-premium`.
3. Choose a region close to West Africa (e.g., `EU (Frankfurt)` or `EU (London)`).
4. Note your database password and wait ~2 minutes for provisioning.

---

## 4. Applying Database Migrations

1. Go to **Supabase Dashboard** -> **SQL Editor**.
2. Click **New Query**.
3. Open `backend/supabase/migrations/20261027000001_create_activations.sql` in this repo.
4. Copy the entire file contents and paste them into the SQL Editor.
5. Click **Run**.
   - This creates:
     * `activations` table with SHA-256 hash indexing.
     * `activation_logs` audit trail.
     * `activation_rate_limits` table.
     * Row Level Security (RLS) policies denying all public/anonymous client access.
     * `redeem_activation` atomic concurrency-safe stored function.

---

## 5. Deploying the Edge Function

### Option A: Using Supabase CLI (Recommended)
```bash
# Log in to Supabase
npx supabase login

# Link your project (find Reference ID in Project Settings)
npx supabase link --project-ref <YOUR_PROJECT_REF>

# Set the Edge Function Secret (The private Ed25519 key generated earlier)
npx supabase secrets set ENTITLEMENT_PRIVATE_KEY_HEX=b1a147771f15ee883b4ef20ebfa94a5e2a4bfdfb7b41e9003af4cb82fdd1ba6c

# Deploy the function
npx supabase functions deploy redeem-activation --no-verify-jwt
```

### Option B: Using Supabase Dashboard Web Interface
1. Go to **Edge Functions** in your Supabase dashboard.
2. Click **New Function** and name it `redeem-activation`.
3. Paste the contents of `backend/supabase/functions/redeem-activation/index.ts`.
4. Under **Function Secrets**, add:
   - Key: `ENTITLEMENT_PRIVATE_KEY_HEX`
   - Value: `b1a147771f15ee883b4ef20ebfa94a5e2a4bfdfb7b41e9003af4cb82fdd1ba6c`

---

## 6. Configuring the Administrator Tools

You have two easy administrator tools to manage sales:
1. **Interactive Web Dashboard** (`backend/admin/admin_dashboard.html`): Runs directly in Chrome/Firefox with zero installation.
2. **Node.js Admin CLI** (`backend/admin/admin_cli.js`): Fast command-line script.

### Setting up `.env`:
Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```
Fill in your credentials from **Supabase Dashboard -> Project Settings -> API**:
```ini
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOi...
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOi...
```

---

## 7. Daily Sales & WhatsApp Delivery Workflow

### Step 1: Pre-generate a batch of codes
Generate 10 or 20 codes in advance:
```bash
node backend/admin/admin_cli.js generate 10 "Batch 1 WhatsApp Sales"
```
Or open `backend/admin/admin_dashboard.html` in your browser, enter 10, and click **Generate Batch**.

### Step 2: Receive ₦1,000 Payment
A candidate contacts you on WhatsApp:
> *"Hello, I want to purchase JAMB CBT Premium."*

You provide your bank account details for a ₦1,000 transfer.

### Step 3: Confirm Payment & Mark Code as Sold
Once the bank alert is confirmed, mark one available code as **SOLD**:
```bash
node backend/admin/admin_cli.js sell JAMB-PREM-XXXX-XXXX "Chinedu Okonkwo 08012345678"
```
*(Or in `admin_dashboard.html`, click **Mark Sold** next to an available code and type the student's name).*

> [!IMPORTANT]
> Unsold codes **cannot** be redeemed. The student cannot activate until you mark it sold. This prevents unconfirmed or leaked codes from being used.

### Step 4: Deliver Code & APK via WhatsApp
Send the student this WhatsApp message:

```
Hello! Thanks for your ₦1,000 payment for JAMB CBT Premium Direct Edition.

Here is your APK download link (or file attached):
[Attached: JAMB_CBT_Premium.apk]

Your unique Lifetime Activation Code is:
*JAMB-PREM-XXXX-XXXX*

How to activate:
1. Install and open the app.
2. Tap "PREMIUM" in the top bar or go to Settings.
3. Paste your code and tap "Activate Premium Now".
4. Once verified, turn off your data — all 40+ PDFs, past questions, and CBT exams will work 100% offline!
```

---

## 8. Handling Device Replacement (Customer Changes Phones)

Each code is locked to 1 phone. If a legitimate customer buys a new phone:
1. Ask the customer to open the app on the new phone, tap **Reset Phone**, and copy their new **Installation ID**.
2. Run the reset command with their original code:
   ```bash
   node backend/admin/admin_cli.js reset JAMB-PREM-XXXX-XXXX "Customer bought new Samsung phone"
   ```
   *(Or click **Reset Device** on `admin_dashboard.html`).*
3. The server clears the old device binding and returns the status to sold. The student can now activate on their new phone immediately.

---

## 9. Configuring the Flutter App

In `lib/config/constants.dart`:
- Set your WhatsApp support phone number:
  ```dart
  static const String supportWhatsAppPhone = '+2348012345678';
  ```
- Build with your Supabase credentials:
  ```bash
  flutter build apk --release \
    --dart-define=SUPABASE_URL=https://your-project-id.supabase.co \
    --dart-define=SUPABASE_ANON_KEY=your-anon-key
  ```

---

## 10. Building the Release APK

To build a standalone APK suitable for direct WhatsApp distribution:
```bash
cd premium_edition
flutter build apk --release --split-per-abi=false
```
The output APK will be at:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 11. Known Limitations & Security Trade-offs

1. **Rooted Devices / Reverse Engineering**: A highly technical person who disassembles the Flutter APK with specialized bytecode modification tools could theoretically bypass client-side checks. However, for 99.9% of Nigerian secondary school and UTME candidates, cryptographic server-side Ed25519 signing and device binding completely prevents casual piracy and code sharing.
2. **One-Time Internet Connection**: The student must be connected to the internet once (for ~2 seconds) during the initial code activation. After that, internet can remain off permanently.

---

## 12. Pre-Launch Checklist

- [ ] Supabase project created and migration script run in SQL Editor.
- [ ] `redeem-activation` Edge Function deployed with `ENTITLEMENT_PRIVATE_KEY_HEX` secret.
- [ ] Support WhatsApp number updated in `lib/config/constants.dart`.
- [ ] Admin tool tested (`node admin_cli.js generate 1` and `sell`).
- [ ] Release APK compiled and tested on an Android device.
- [ ] WhatsApp message template saved on founder's phone.
