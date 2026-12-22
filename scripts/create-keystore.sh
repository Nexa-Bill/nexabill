#!/usr/bin/env bash
# Creates the Android release keystore ONCE and prints the 4 GitHub secrets. KEEP THE .jks FILE SAFE - without it you can never update the app.
set -e
read -p "Key alias [nexabill]: " ALIAS; ALIAS=${ALIAS:-nexabill}
read -s -p "Keystore password (min 6 chars): " PASS; echo
keytool -genkeypair -v -keystore nexabill-release.jks -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$PASS" -keypass "$PASS" -dname "CN=NexaBill, O=NexaBill, C=AE"
echo; echo "=== Add these in GitHub: Settings > Secrets and variables > Actions ==="
echo "ANDROID_KEY_ALIAS      = $ALIAS"
echo "ANDROID_STORE_PASSWORD = (the password you typed)"
echo "ANDROID_KEY_PASSWORD   = (same password)"
echo "ANDROID_KEYSTORE_BASE64 = (text below)"; base64 -w0 nexabill-release.jks 2>/dev/null || base64 nexabill-release.jks; echo
echo "BACK UP nexabill-release.jks in 2 safe places. Never commit it."
