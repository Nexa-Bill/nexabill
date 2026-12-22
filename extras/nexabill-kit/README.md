# NexaBill — Billing, IMEI POS & Service Management Kit

Professional starter & GitHub Actions kit for **NexaBill** (UAE VAT 5% / India GST / Non-Tax, IMEI serial tracking, Used Phone intake, Repair Job Cards with WhatsApp sharing, 58mm/80mm ESC/POS + A5 PDF printing, 1-month free trial + 1–5 year subscription verification, and In-App APK updates).

## Included Files
- `.github/workflows/build-nexabill-apk.yml` — Flutter Android APK build & GitHub Release workflow (with Drift `build_runner`, ProGuard/signing checks, and artifact upload)
- `database/schema.sql` — PostgreSQL/Supabase schema + `verify_and_renew_subscription` RPC (1–5 years only)
- `supabase/functions/verify-subscription/index.ts` — Signed HMAC-SHA256 subscription verification Edge Function
- `supabase/functions/renew-subscription/index.ts` — Signed HMAC-SHA256 renewal Edge Function
- `android/app/proguard-rules.pro` — R8/ProGuard rules
- `android/app/src/main/AndroidManifest.xml` — Camera, Bluetooth printer, Storage & FileProvider config
- `android/app/src/main/res/xml/file_paths.xml` — FileProvider paths
- `android/app/src/main/res/xml/device_filter.xml` — USB OTG thermal printer filter
- `android/app/src/main/kotlin/com/nexabill/pos/MainActivity.kt` — USB OTG permission + chunked ESC/POS + FileProvider URI bridge
- `lib/core/database/tables.dart` — Drift SQLite table definitions
- `lib/core/printing/escpos_test_receipt.dart` — ESC/POS receipt builder & transport interface
- `lib/core/printing/escpos_invoice_builder.dart` — 58mm/80mm invoice ESC/POS builder
- `lib/core/printing/tcp_printer_transport.dart` — Network TCP (Port 9100) printer transport
- `lib/core/printing/usb_otg_printer_transport.dart` — Android USB OTG printer transport
- `lib/core/printing/nexabill_whatsapp_pdf_service.dart` — A4/A5 PDF generator + `share_plus` + UAE/India phone normalizer
- `lib/features/repair_jobs/repair_whatsapp_service.dart` — Service stage WhatsApp sharing
- `lib/features/settings/nexabill_settings_screen.dart` — VAT, Ads, Printer, A5 Print, Update & About (version) settings
- `lib/features/subscription/subscription_service.dart` — 1-month free trial + 1–5 year renewal model
- `lib/features/subscription/hmac_verifier.dart` — HMAC-SHA256 verification helper
- `lib/features/subscription/nexabill_renew_client.dart` — Renewal API client
- `lib/features/subscription/nexabill_subscription_storage.dart` — Secure storage & offline grace evaluation
- `lib/features/subscription/subscription_access_provider.dart` — Riverpod access provider
- `lib/features/subscription/subscription_renewal_banner.dart` — Trial/Grace/Expired banner widget
- `lib/features/subscription/nexabill_renew_dialog.dart` — 1–5 year renewal dialog
- `lib/features/updates/app_update_service.dart` — Remote `version.json` update checker
- `update-manifest.example.json` — Sample `version.json` for GitHub Releases / CDN
