# NexaBill — All-in-One POS, IMEI & Service Management Kit (v3)

Vyapar-inspired professional starter kit for **NexaBill** with **Multi-Device Cloud Auth & Sync (Mobile + PC)**, **Bilingual English/Arabic A5 & Thermal Print Themes**, **Transaction Messages (WhatsApp)**, **Party & Item Settings**, **Sync, Share & Backup**, **Company/Help/Versions/Refresh**, UAE VAT 5% / India GST / Non-Tax, Repair Job Cards, 1-month free trial + 1–5 year subscriptions, and In-App APK updates.

## What's New in v3 (Inspired by Vyapar Settings)
- `lib/features/settings/nexabill_full_settings.dart` — Full settings model & UI covering:
  - **General & Company:** Passcode lock, Currency (`AED`/`INR`), Decimal places, TRN/GSTIN, Stop Sale on Negative Stock, Multi-Firm toggle
  - **Transaction Message:** Personal WhatsApp / Business integration, recipient toggles (`Send to Party`, `Copy to Self`, `Update Message`), auto-message triggers (`Sale`, `Purchase`, `Payment In/Out`, `Sales Return`, `Estimate`, `Delivery Note`, `Repair Updates`), and `Web invoice link`
  - **Print Settings (Regular & Thermal Themes):** `Tally VAT Theme`, `VAT Theme 1`, `Bilingual Theme (English + Arabic)`, `Thermal 58mm/80mm`, Paper Size (`A4`, `A5`, `Thermal`), Orientation (`Portrait`/`Landscape`), Company Logo/Address/Phone/TRN toggles, Alternate Language (`Arabic`), and QR Code (`Pay To`)
  - **Party & Item:** Party current balance display, credit limits, IMEI/Serial tracking toggle, Low stock alerts
  - **Sync, Share & Backup:** Auto Backup interval, Last Backup timestamp, Transaction History log, Manual Refresh / Sync button
  - **Header Utilities:** Company switcher, Help / WhatsApp Support, Versions & About, Shortcuts, Manual Refresh
- `lib/features/dashboard/nexabill_dashboard_screen.dart` — Vyapar-style Home Dashboard (`Total Receivable`, `Total Payable`, `Cash in Hand`, `Low Stock Items`, `Stock Value`, `Total Sale` chart placeholder, Quick `+ Add Sale` / `+ Add Purchase` buttons)
- `database/schema.sql` — Updated PostgreSQL/Supabase schema with `tenant_settings`, `tenant_devices`, `tenant_subscriptions`, `subscription_payments`, and `verify_and_renew_subscription` RPC (1–5 years only)
