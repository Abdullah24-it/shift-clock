# One-time setup of the Android release signing key.
#
# Creates the key (outside the project folder), stores it as GitHub
# secrets for the Release workflow, and writes android/key.properties
# (git-ignored) so local release builds use the same key.
#
# Run from the project folder:  .\tool\setup_signing.ps1
# BACK UP the .jks file and remember the password: without them you can
# never install an update over the app on the tablet again.

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$keystore = Join-Path $HOME 'toko-frederik-upload.jks'
$alias = 'upload'

if (Test-Path $keystore) {
    Write-Host "Using existing key: $keystore"
} else {
    $keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
    if (-not $keytool) { $keytool = "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe" }
    if (-not (Test-Path $keytool)) { throw 'keytool not found. Install a JDK or Android Studio.' }
}

$secure = Read-Host 'Choose a password for the signing key (min. 6 characters)' -AsSecureString
$password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
if ($password.Length -lt 6) { throw 'Password must be at least 6 characters.' }

if (-not (Test-Path $keystore)) {
    & $keytool -genkeypair -keystore $keystore -alias $alias `
        -keyalg RSA -keysize 2048 -validity 10000 `
        -storepass $password -keypass $password `
        -dname 'CN=Toko Frederik, O=Toko Frederik, C=NL'
    if ($LASTEXITCODE -ne 0) { throw 'keytool failed.' }
    Write-Host "Created key: $keystore"
}

Push-Location $projectRoot
try {
    # --body instead of a pipe: Windows PowerShell adds a line break to piped text.
    gh secret set ANDROID_KEYSTORE_BASE64 --body ([Convert]::ToBase64String([IO.File]::ReadAllBytes($keystore)))
    if ($LASTEXITCODE -ne 0) { throw 'gh secret set failed.' }
    gh secret set ANDROID_KEYSTORE_PASSWORD --body $password
    if ($LASTEXITCODE -ne 0) { throw 'gh secret set failed.' }
    gh secret set ANDROID_KEY_ALIAS --body $alias
    if ($LASTEXITCODE -ne 0) { throw 'gh secret set failed.' }
} finally {
    Pop-Location
}

$storeFile = $keystore.Replace('\', '/')
@"
storeFile=$storeFile
storePassword=$password
keyPassword=$password
keyAlias=$alias
"@ | Set-Content -Encoding ascii (Join-Path $projectRoot 'android\key.properties')

Write-Host ''
Write-Host 'Done. GitHub secrets are set and android/key.properties is written.'
Write-Host "Now back up $keystore and the password (e.g. in a password manager)."
