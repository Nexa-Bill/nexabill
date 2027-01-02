# NexaBill — Billing, POS, IMEI & Service Management

One app for **Windows (EXE installer)**, **Android (APK)** and any browser. UAE VAT invoices, POS, IMEI/warranty, job orders, purchases, cheques, payroll, reports.
Offline-first with Cloud (Firebase) + LAN sync, team logins with roles, professional backups.

## Everything is in **Settings**
Branding (app name + logo) • My PIN • Team members & roles • Company, VAT & printing • Sync (Cloud/LAN) • Server Backup Center • Updates.
Branding is saved with your data and syncs to every device.

## Releases & updates (automatic)
Every push to `main` builds and publishes a GitHub Release (`v1.0.<run>`) with `NexaBill_Setup_<ver>.exe`, `NexaBill-<ver>.apk` and `version.json`. To choose the version yourself: `git tag v1.2.0 && git push --tags`.
- **Windows:** Settings → Updates → *Check*. "Install Update Now" downloads the installer, backs up your data and installs over the old version silently. Data folder is never touched.
- **Android:** the app notices a new release (once a day) and opens the APK download. Android updates in place **only if the APK is signed with the same key every time** → do the keystore step below.
- Repository must be **public** for in-app update checks (Settings → Updates → GitHub repo `owner/name`).

## Android signing (do once)
1. Run `scripts/create-keystore.sh` (or `.ps1` on Windows). It creates `nexabill-release.jks` and prints the secrets.
2. GitHub → Settings → Secrets and variables → Actions → add `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`.
3. **Back up the .jks file and password in two safe places.** If lost, existing users can never update — they would have to uninstall.
Without these secrets CI still builds, but as a *debug* APK (not suitable for updates).

## Data locations (PC)
`D:\NexaBill\{Data,Backups,Logs}` (falls back to the app folder if no D: drive). Installs of the old "Novastar" version keep using `D:\NovastarMobileERP`, so no data is lost.
Backups: daily + 30-min snapshots, integrity-checked, restore from Settings → Server Backup Center. LAN API protected by a token (`Data\config.json`).

## Notes
- App ID is `com.nexabill.pos` (new app on Android: move data from the old app via Settings → Backup JSON, or Cloud/LAN sync).
- `extras/nexabill-kit/` holds the earlier Flutter/Supabase kit (subscription/licensing schema, ProGuard, USB printer files) kept for future licensing work; it is not wired into this app.

## Licensing & selling to other companies
- Every install starts with a **30-day free trial**. After that a signed **license key** (1–5 year plans) is required; when expired only Settings/backup/export stay open — no data is ever locked.
- **One-time setup:** make a random secret (e.g. `openssl rand -hex 24`), save it as GitHub secret **`LICENSE_SECRET`**, and keep a copy privately. Builds embed it; without it a dev secret is used (do not sell such builds).
- **Issue / renew a key:** open `tools/license_generator.html` in a browser, enter the secret, company name, plan, and (for renewals) the customer's current expiry → send the key. Customer pastes it in *Settings → License & Subscription*.
- Put your own WhatsApp/e-mail in `VENDOR` at the top of the license block in `www/index.html` so *Request renewal* reaches you.
- Keys are verified offline. This stops casual sharing; for stronger control later, move verification to a server (see `extras/nexabill-kit/database/schema.sql`).

## Countries
First launch asks the country: **UAE** (VAT 5%, AED, TRN, Arabic/English invoice), **Saudi Arabia** (VAT 15%, SAR, 15-digit VAT No., Arabic/English), **India** (GST 18%, INR, GSTIN, CGST+SGST split, states), **Other**. All are editable in Settings → Country, Tax & Printing.
Print formats: A4, A5, 80 mm, 58 mm. Invoice themes: Classic, Modern Blue, Minimal, Bold Dark.

## One company = one cloud account (v1.1)
Sign in with the **same email or mobile number + password on every phone/PC** and all devices share one company, one set of users, one license. Header **↻ Refresh** syncs the device and tells every other device on the account to refresh (they also auto-sync every 15 s).

**One-time Firebase setup (free plan is enough)**
1. Firebase console → your project → *Authentication → Sign-in method → Email/Password → Enable*.
2. *Realtime Database → Rules* → paste, then Publish (each company can only read/write its own data):
```
{ "rules": { "nexabill": { "$uid": { ".read": "auth.uid === $uid", ".write": "auth.uid === $uid" } } } }
```
3. *Project settings → General → Web API Key* — copy it.
4. Easiest for customers: add GitHub secrets **`FIREBASE_DB_URL`** (e.g. `https://xxxx-default-rtdb.firebaseio.com`) and **`FIREBASE_API_KEY`**; builds then come pre-configured and customers only type email/mobile + password. (Or enter both once in Settings → Sync.)

**Notes**
- Mobile number login is a username (stored as `<number>@phone.nexabill.app`); there is no SMS OTP. Type it **with country code** every time (e.g. 9715…, 91940…). A forgotten password for a mobile account must be reset by you in the Firebase console; email accounts can use Firebase's reset mail.
- Data of all customers sits in *your* Firebase project, isolated by the rules above. Tell customers; or let a company use its own Firebase project (Settings → Sync).
- Local team PINs/roles still work inside the account and sync with it.
- Support: WhatsApp +91 94000 16333 (header Help button). Change in `VENDOR` / header markup if needed.

## Service module & WhatsApp updates (v1.2)
- "Job" is now **Service** (menu, bottom bar, dashboard). New services are numbered `SRV-n` (old `JOB-n` records keep working, incl. billing check).
- When a service is created with the customer's WhatsApp number — or its status changes — a **WhatsApp update** window opens with a ready message (Received / Diagnosing / Waiting parts / Ready / Delivered). *Open WhatsApp* launches the WhatsApp app on phones and WhatsApp Web / desktop on a PC. Local numbers get the country code automatically (UAE 971, KSA 966, India 91).
- **About & Updates** is in the ☰ menu (mobile and PC): version, license, account, *Check for updates*.
- Firebase URL is built in (`FB_FALLBACK` in `www/index.html`); add secret `FIREBASE_API_KEY` (and optionally `FIREBASE_DB_URL`) so customers never type either.
