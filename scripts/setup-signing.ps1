# One-time setup for a NEW Android signing identity. Existing apps must reuse their key.
$ErrorActionPreference = 'Stop'
$repo = 'aandrsta/suar'
$key = Join-Path $HOME '.android/suar-release.p12'
if ((Test-Path -LiteralPath $key)) {
    throw "Kunci sudah ada di $key. Gunakan kunci tersebut dan ikuti petunjuk README."
}
$names = & gh secret list --repo $repo --json name --jq '.[].name'
if ($LASTEXITCODE -ne 0) { throw 'Periksa gh auth login dan akses admin ke repo.' }
foreach ($name in 'KEYSTORE_BASE64', 'KEYSTORE_PASSWORD', 'KEY_ALIAS', 'KEY_PASSWORD') {
    if ($names -contains $name) { throw "Secret $name sudah ada. Setup dibatalkan." }
}
Write-Host "Kunci baru akan dibuat di $key dan disimpan sebagai Actions secrets di $repo."
Write-Host 'Untuk memperbarui APK lama, gunakan kunci lama sesuai README.'
if ((Read-Host 'Buat dan unggah kunci BARU? [y/N]') -ne 'y') { return }

$secret = Read-Host 'Password baru (minimal 12 karakter ASCII, simpan di password manager)' -AsSecureString
try {
    $password = [Net.NetworkCredential]::new('', $secret).Password
    if ($password -notmatch '^[!-~]{12,}$') { throw 'Gunakan minimal 12 karakter ASCII tanpa spasi.' }
    New-Item -ItemType Directory -Force -Path (Split-Path $key) | Out-Null
    $env:SUAR_STORE_PASS = $password
    & keytool -genkeypair -keystore $key -storetype PKCS12 -alias suar -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=Suar' -storepass:env SUAR_STORE_PASS
    if ($LASTEXITCODE -ne 0) { throw 'Pembuatan kunci gagal.' }
    [Convert]::ToBase64String([IO.File]::ReadAllBytes($key)) | gh secret set KEYSTORE_BASE64 --repo $repo
    if ($LASTEXITCODE -ne 0) { throw 'Gagal menyimpan KEYSTORE_BASE64. Lanjutkan secara manual sesuai README.' }
    $password | gh secret set KEYSTORE_PASSWORD --repo $repo
    if ($LASTEXITCODE -ne 0) { throw 'Gagal menyimpan KEYSTORE_PASSWORD. Lanjutkan secara manual sesuai README.' }
    Write-Host "Siap. Cadangkan $key dan password di tempat aman."
} finally {
    Remove-Item Env:SUAR_STORE_PASS -ErrorAction SilentlyContinue
    $password = $null
    $secret.Dispose()
}
