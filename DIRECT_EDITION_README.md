# JAMB CBT Premium Direct Edition — Founder & Administrator Manual

Welcome to the **JAMB CBT Premium Direct Edition** repository. This edition is engineered for direct distribution to Nigerian UTME candidates outside Google Play (distributed directly via WhatsApp and APK sharing for ₦1,000 one-time payment).

---

## 1. What the Project Does

JAMB CBT Premium Direct Edition is a standalone, offline-first exam preparation app for Nigerian students. It delivers:
- **Over 40 bundled offline study PDFs**: Including JAMB syllabus volumes for Physics (I–IV), Chemistry (I–III), Biology (I–V), and Use of English (I–V), official past question collections with answers, and university Post-UTME screening packages (UNILAG, UI, UNILORIN, OAU, ABU, BUK, DELSU, FUTA, UNIBEN, UNN, UNIPORT).
- **Offline CBT Practice & Mock Exams**: Complete offline question banks with timer, instant scoring, answer explanations, and performance tracking.
- **Zero Ads**: Suppresses AdMob banners, interstitials, and rewarded ads when Premium is active.
- **Asymmetric Cryptographic Entitlement Verification**: Uses Ed25519 digital signatures. Once activated via a one-time internet check, lifetime Premium access persists offline permanently.

---

## 2. Project Architecture

```
                                  [ STUDENT PHONE ]
                          ┌───────────────────────────────┐
                          │     JAMB CBT Premium App      │
                          │ (com.nakudin.jambcbtpremium)  │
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
                                   │ Atomic DB RPC (service_role)
                                   ▼
                    ┌───────────────────────────────┐
                    │      PostgreSQL Database      │
                    │ - activations (hashed codes)  │
                    │ - activation_logs (audit)     │
                    │ - admin_users (allowlist)     │
                    │ - Hardened RLS & search_path  │
                    └──────────────▲────────────────┘
                                   │ Authenticated Admin JWT
                    ┌──────────────┴────────────────┐
                    │     Supabase Edge Function    │
                    │           (admin-api)         │
                    └──────────────▲────────────────┘
                                   │ HTTPS / Auth JWT
                    ┌──────────────┴────────────────┐
                    │     Founder Admin Console     │
                    │   (backend/admin/dashboard)   │
                    │ - Generate codes in batches   │
                    │ - Confirm ₦1,000 & mark sold  │
                    │ - Reset device binding        │
                    │ - Zero client secret exposure │
                    └───────────────────────────────┘
```

---

## 3. Required Tools

1. **Flutter SDK**: Version 3.2.0 or newer (built & verified with Flutter 3.47.4 / Dart 3.13.3).
2. **Node.js**: Version 18+ (for admin scripts and keypair generation).
3. **Supabase Account**: Free tier project at [supabase.com](https://supabase.com).
4. **Android SDK & Build Tools**: For building the release APK (`flutter build apk`).
5. **Modern Web Browser**: Chrome, Edge, Firefox, or Safari for accessing the private Admin Dashboard.

---

## 4. How to Protect the Original App

The original Google Play codebase remains completely untouched in `original_repo/` or on the main branch. 

To ensure both versions can coexist on the same student's phone without overwriting or conflicting:
- **Application ID**: The Direct Edition uses `com.nakudin.jambcbtpremium` (configured in `android/app/build.gradle`). The original Google Play edition uses `com.nakudin.jambcbt`.
- **App Display Name**: `JAMB CBT Premium` (configured in `AndroidManifest.xml`).
- **No Google Play Billing**: The Direct Edition does not depend on or use in-app billing libraries.

---

## 5. How to Configure Supabase

1. Sign in to [supabase.com](https://supabase.com) and click **New project**.
2. Project Name: `jamb-cbt-premium`.
3. Choose a region close to your target audience (e.g., `EU (Frankfurt)` or `EU (London)`).
4. Save your database password securely.
5. In **Project Settings** -> **API**, locate:
   - **Project URL** (e.g., `https://abcdefghijklm.supabase.co`)
   - **anon / public key** (safe to embed in app compile-time defines)
   - **service_role key** (keep secret; used only on server side)

---

## 6. How to Apply Database Migrations

Apply the two SQL migrations in the Supabase Dashboard **SQL Editor** in this exact order:

### Migration 1: Base Activation Schema
1. Open `backend/supabase/migrations/20261027000001_create_activations.sql`.
2. Copy the entire file content, paste it into the **SQL Editor**, and click **Run**.
3. Creates: `activations`, `activation_logs`, `activation_rate_limits`, and initial `redeem_activation` RPC.

### Migration 2: Security Hardening & Admin Roles
1. Open `backend/supabase/migrations/20261028000001_security_hardening_and_admin_roles.sql`.
2. Copy the entire file content, paste it into the **SQL Editor**, and click **Run**.
3. Enforces:
   - Fixed `search_path = public, pg_temp` on all privileged functions.
   - Creates `admin_users` table and revokes public table access.
   - Denies `anon` and `authenticated` access to activation tables.
   - Grants execute permissions exclusively to `service_role`.
   - Creates admin RPC functions (`admin_insert_codes`, `admin_mark_code_sold`, `admin_reset_device_binding`, `admin_revoke_code`, `admin_get_stats`, `admin_list_codes`, `admin_get_logs`).

---

## 7. How to Deploy the Edge Functions

Deploy two Edge Functions: `redeem-activation` and `admin-api`.

### Option A: Using Supabase CLI (Recommended)
```bash
# 1. Log in to your Supabase account
npx supabase login

# 2. Link your local directory to your remote project
npx supabase link --project-ref <YOUR_PROJECT_REF_ID>

# 3. Deploy the public redemption function
npx supabase functions deploy redeem-activation --no-verify-jwt

# 4. Deploy the private admin function
npx supabase functions deploy admin-api --no-verify-jwt
```

### Option B: Using Supabase Dashboard Web Interface
1. Go to **Edge Functions** in your Supabase dashboard.
2. Click **New Function** -> Name: `redeem-activation` -> Paste `backend/supabase/functions/redeem-activation/index.ts`.
3. Click **New Function** -> Name: `admin-api` -> Paste `backend/supabase/functions/admin-api/index.ts`.

---

## 8. How to Generate and Configure the Signing Key Pair

Run the key generator on your secure local workstation:
```bash
node backend/admin/generate_keys.js
```

This outputs:
1. `ENTITLEMENT_PRIVATE_KEY_HEX`: A 64-character private seed. Keep this strictly secret!
2. `ENTITLEMENT_PUBLIC_KEY_HEX`: A 64-character public verification key.

Configure the public verification key in `lib/config/constants.dart`:
```dart
static const String entitlementPublicKeyHex = '<YOUR_GENERATED_PUBLIC_KEY_HEX>';
```

---

## 9. How to Set Server Secrets

Set the private signing key in Supabase secrets so the Edge Function can sign entitlements:

### Using Supabase CLI:
```bash
npx supabase secrets set ENTITLEMENT_PRIVATE_KEY_HEX=<YOUR_GENERATED_PRIVATE_KEY_HEX>
```

### Using Supabase Dashboard:
1. Go to **Project Settings** -> **Edge Functions** (or **Edge Functions** -> **Secrets**).
2. Click **Add new secret**.
3. Name: `ENTITLEMENT_PRIVATE_KEY_HEX`
4. Value: `<YOUR_GENERATED_PRIVATE_KEY_HEX>`
5. Click **Save**.

> [!WARNING]
> Never commit the private key to Git, never put it in `.env.example`, and never embed it in the Flutter app source or assets.

---

## 10. How to Configure the Admin Allowlist

Ordinary users cannot access administrative endpoints. To designate an administrator:

1. In Supabase Dashboard, go to **Authentication** -> **Users** -> Click **Add user** -> **Create user**.
2. Enter your administrator email (e.g., `admin@jambcbt.app`) and a strong password. Click **Create user**.
3. Copy the created user's **User UID** (UUID).
4. Go to **SQL Editor** and run:
   ```sql
   INSERT INTO public.admin_users (user_id, email)
   VALUES ('<PASTE_USER_UID_HERE>', 'admin@jambcbt.app')
   ON CONFLICT (user_id) DO NOTHING;
   ```
5. This user is now authorized on the server side to perform administrative actions.

---

## 11. How to Access the Private Admin Dashboard

Open `backend/admin/admin_dashboard.html` in your web browser (Chrome, Edge, Firefox):
```bash
# Double-click backend/admin/admin_dashboard.html or open via local file path:
# file:///c:/Users/LAB/Desktop/JAMB%20CBT%20PREMIUM/premium_edition/backend/admin/admin_dashboard.html
```
The browser uses official Supabase Auth to obtain a secure session token and calls the server-side `admin-api` Edge Function. The browser never receives or stores your Service-Role key or private signing key.

---

## 12. How to Create the First Administrator Account

Follow the steps in **Section 10**. Once the user is registered in Supabase Auth and listed in `public.admin_users`, log in via `admin_dashboard.html` with:
- Project URL: `https://<YOUR_PROJECT_ID>.supabase.co`
- Supabase Anon Key: `<YOUR_ANON_PUBLIC_KEY>`
- Administrator Email & Password

---

## 13. How to Generate an Individual Code

In `admin_dashboard.html`:
1. Go to the **⚡ Generate Codes** tab.
2. Set Quantity to `1`.
3. Note: `Direct payment on WhatsApp`.
4. Click **Generate Secure Batch**.
5. The code (e.g., `JAMB-PREM-K8X9-2M4P`) is displayed on screen.

Or via CLI:
```bash
node backend/admin/admin_cli.js generate 1 "Customer Direct"
```

---

## 14. How to Generate a Batch

In `admin_dashboard.html`:
1. Go to the **⚡ Generate Codes** tab.
2. Set Quantity to `20` (or up to 100).
3. Batch Note: `October WhatsApp Batch 1`.
4. Click **Generate Secure Batch**.
5. Click **📋 Copy All** to save the plaintext codes to your clipboard or offline notes.

---

## 15. How to Confirm Payment and Mark a Code Sold

When a student sends ₦1,000 via bank transfer:
1. Verify the ₦1,000 credit alert independently in your bank app.
2. In `admin_dashboard.html`, find an available code and click **Mark Sold**.
3. Enter the customer's name, phone number, and transaction note (e.g. `Ibrahim Musa 08145455720 - Access Bank Ref 9923`).
4. Click **Confirm & Mark Sold**.
5. The status changes to `sold`. The code is now eligible for one-time redemption by the student.

> [!IMPORTANT]
> A code with status `available` (unsold) **cannot** be redeemed. The app will reject it with a clear message asking the user to confirm payment with support.

---

## 16. How to Copy and Send a Code Through WhatsApp

Send the paying student this pre-formatted message on WhatsApp:

```
Hello! Thank you for your ₦1,000 payment for JAMB CBT Premium Direct Edition.

Here is your APK download link (or file attached):
[Attach: JAMB_CBT_Premium.apk]

Your unique Lifetime Activation Code is:
*JAMB-PREM-XXXX-XXXX*

How to activate:
1. Install and open the app.
2. Tap "PREMIUM" in the top bar or go to Settings -> Activate.
3. Paste your code and tap "Activate Premium Now".
4. Once activated, all 40+ PDFs, past questions, and CBT exams will work 100% offline!
```

---

## 17. What the Customer Sees When Entering the Code

1. **Input & Paste**: The customer types or pastes their code (`JAMB-PREM-XXXX-XXXX`) into the activation field.
2. **One-Time Validation**: The app makes an HTTPS POST request to the `redeem-activation` Edge Function.
3. **Instant Feedback**:
   - On success: Displays a green confirmation message (*"JAMB CBT Premium activated successfully! You now have permanent offline access."*), unlocks all PDF study materials and past questions, and suppresses ads.
   - On error: Displays an explanation (e.g., code already redeemed, code not marked sold, invalid format) and provides a one-click button to message your WhatsApp support number (`+2348145455720`).

---

## 18. How Offline Access Works

1. During first-time redemption, the Supabase Edge Function returns a deterministic JSON entitlement payload signed with the Ed25519 private key.
2. The Flutter app cryptographically verifies the signature against the embedded public verification key and validates that the `installation_id` in the signature matches the local device installation ID.
3. The verified entitlement is saved in persistent Hive local storage.
4. On every subsequent app launch, `EntitlementService.init()` reads and re-verifies the signature and device binding **completely offline**. Zero internet connection or recurring server check is required.

---

## 19. How to Manually Reset a Device Binding

When a student legitimately replaces their phone:
1. Ask the customer to open the app on their new phone, tap **Reset Phone** on the activation screen, and send you their new **Installation ID**.
2. In `admin_dashboard.html`, find the student's redeemed record and click **Reset Device**.
3. Enter the reason (e.g., `Student replaced damaged Tecno with Samsung A14`).
4. Click **Reset Device Binding**.
5. The server clears the existing installation ID binding, increments the reset audit counter, and sets status back to `sold`.
6. The student enters the same purchased code on their new phone and activates immediately.

---

## 20. How to Revoke a Code

If a payment is reversed, charged back, or fraudulent:
1. In `admin_dashboard.html`, click **Revoke** next to the record.
2. Enter the reason (e.g., `Reversed bank transfer / fake alert`).
3. Click **Permanently Revoke**. The code can never be redeemed again.

---

## 21. How to Configure Support WhatsApp (+2348145455720)

The support number is configured in `lib/config/constants.dart`:
```dart
static const String supportWhatsAppPhone = '+2348145455720';
```
When clicked on the activation screen, it opens:
`https://wa.me/2348145455720?text=Hello!%20I%20need%20help%20with%20my%20JAMB%20CBT%20Premium%20activation.`

To change this number in the future, simply update `supportWhatsAppPhone` in `lib/config/constants.dart`.

---

## 22. How to Build a Signed APK

Build the standalone release APK with your Supabase credentials:

```bash
cd premium_edition

flutter build apk --release \
  --split-per-abi=false \
  --dart-define=SUPABASE_URL="https://your-project.supabase.co" \
  --dart-define=SUPABASE_ANON_KEY="your-anon-public-key"
```

The compiled APK will be at:
`build/app/outputs/flutter-apk/app-release.apk`

---

## 23. How to Install and Test the APK on an Android Phone

1. Connect your Android phone via USB or transfer the APK via WhatsApp / Google Drive.
2. Tap the APK to install (enable *"Install unknown apps"* if prompted).
3. Open the app — verify that the title is `JAMB CBT Premium`.
4. Go to **Library** -> Open a free preview volume (Use of English Vol I) -> Confirm it opens offline.
5. Attempt to open a locked volume -> Confirm the Premium unlock gate appears.
6. Enter a test sold code -> Activate -> Confirm all 40+ materials and CBT tests unlock.
7. Turn off Wi-Fi and mobile data -> Force close the app -> Reopen -> Confirm Premium remains 100% active offline.

---

## 24. How to Back Up the Android Signing Key

If using a release keystore:
1. Keep your `.jks` file (e.g., `android/upload-keystore.jks`) in a secure offline location (e.g., encrypted USB drive or password manager).
2. Keep `android/key.properties` strictly ignored in `.gitignore`.
3. Never commit keystores, passwords, or credentials to version control.

---

## 25. Security Limitations & Known Risks

1. **Offline Entitlement Limitation**: Because the entitlement is verified offline via public key cryptography, an already activated device that never connects to the internet again will not automatically receive remote revocation signals. Device binding resets only take effect when a device attempts to redeem or communicate with the server.
2. **Rooted Devices & Disassembly**: A determined attacker with root access and bytecode decompilation tools could patch binary checks locally. However, for Nigerian UTME secondary school candidates, Ed25519 asymmetric cryptography and device binding completely prevent unauthorized code sharing and casual piracy.
3. **Installation Identifier**: The device installation ID is a cryptographically generated UUID v4 stored in secure app storage. It distinguishes installations without collecting intrusive hardware identifiers (IMEI, MAC, Android ID) in accordance with privacy best practices.

---

## 26. Pre-Launch Checklist

- [ ] Supabase project created in an appropriate region.
- [ ] Migration `20261027000001_create_activations.sql` executed.
- [ ] Migration `20261028000001_security_hardening_and_admin_roles.sql` executed.
- [ ] Edge Function `redeem-activation` deployed.
- [ ] Edge Function `admin-api` deployed.
- [ ] Secret `ENTITLEMENT_PRIVATE_KEY_HEX` configured in Supabase.
- [ ] Matching public key set in `AppConstants.entitlementPublicKeyHex`.
- [ ] Administrator user created in Supabase Auth and added to `public.admin_users`.
- [ ] Support WhatsApp number verified as `+2348145455720` in `lib/config/constants.dart`.
- [ ] Unit tests pass: `flutter test test/entitlement_test.dart test/study_materials_test.dart`.
- [ ] Standalone release APK built and verified on a physical Android device.
- [ ] WhatsApp delivery message template saved on founder's phone.
