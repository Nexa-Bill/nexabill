# Windows: run in PowerShell (needs Java: keytool). Creates the Android release keystore ONCE.
$alias = Read-Host "Key alias [nexabill]"; if (-not $alias) { $alias = "nexabill" }
$pass = Read-Host "Keystore password (min 6 chars)"
keytool -genkeypair -v -keystore nexabill-release.jks -alias $alias -keyalg RSA -keysize 2048 -validity 10000 `
  -storepass $pass -keypass $pass -dname "CN=NexaBill, O=NexaBill, C=AE"
$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes("nexabill-release.jks"))
Set-Content -Path keystore_base64.txt -Value $b64
Write-Host "`nAdd these GitHub secrets (Settings > Secrets and variables > Actions):"
Write-Host "ANDROID_KEY_ALIAS = $alias"; Write-Host "ANDROID_STORE_PASSWORD = <your password>"; Write-Host "ANDROID_KEY_PASSWORD = <same password>"
Write-Host "ANDROID_KEYSTORE_BASE64 = contents of keystore_base64.txt"
Write-Host "BACK UP nexabill-release.jks safely. Never commit it."
