# ZEBRA GUARDIAN BUILD +33 â€” private test APK for Tony's review
# Adapted from build-v24.ps1 (the +22/+24 recipe by Cosmo).
# Release build with key.properties PARKED so it signs with the
# debug cert, same as +24/+25/+26, so it installs over the previous
# build and keeps app data. Upload key untouched for Play builds.
# Fix vs the failed +33 attempts: build WITH --flavor production.
# Plain `flutter build apk` (no flavor) "fails" on this flavored
# project because Flutter looks for the APK at the default path.
# Split-build recipe (2026-12-04): Flutter-driven Gradle locks on
# this machine at :app:cleanMergeProductionReleaseAssets, so Dart
# and assets go through `flutter pub get` and the APK through
# Gradle directly. -PallowDebugSigning is the explicit opt-in the
# fail-closed signing guard (android/app/build.gradle.kts, code-
# review H1) requires for a tester production build with
# key.properties parked; without it the build refuses to sign
# with the debug key.
$ErrorActionPreference = 'Stop'

Write-Host 'STEP 1: setup'
$env:JAVA_HOME = 'C:\Users\tonyj\.gradle\jdks\eclipse_adoptium-21-amd64-windows.2'
Set-Location 'D:\code\Mobile_Apps\flutter_app\Zebra_Guardian'

Write-Host 'STEP 2: verify version is 1.1.0+33'
Select-String -Path pubspec.yaml -Pattern '^version:'
if (-not (Select-String -Path pubspec.yaml -Pattern '^version: 1\.1\.0\+33' -Quiet)) {
    throw 'pubspec.yaml is not at 1.1.0+33. Stop.'
}

Write-Host 'STEP 2b: sync local.properties versionCode (direct Gradle reads it; pub get does not update it)'
(Get-Content android\local.properties) -replace 'flutter.versionCode=.*','flutter.versionCode=33' | Set-Content android\local.properties

Write-Host 'STEP 3: park key.properties (debug cert)'
$parked = $false
if (Test-Path android\key.properties) {
    Move-Item android\key.properties android\key.properties.parked -Force
    $parked = $true
    Write-Host 'key.properties parked'
}

try {
    Write-Host 'STEP 4: clean'
    Get-Process flutter_tester -ErrorAction SilentlyContinue | Stop-Process -Force
    & .\android\gradlew.bat --stop
    Start-Sleep -Seconds 2
    for ($i = 1; $i -le 3; $i++) {
        Remove-Item -Recurse -Force build -ErrorAction SilentlyContinue
        if (-not (Test-Path build)) { break }
        Start-Sleep -Seconds 2
    }
    if (Test-Path build) { throw 'Could not delete the build folder.' }

    Write-Host 'STEP 5: build production release APK (direct Gradle)'
    & 'C:\Users\tonyj\flutter\flutter\bin\flutter.bat' pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }
    # Gradle must run from the android/ directory: from the repo
    # root it walks up and finds a stray D:\code\settings.gradle.kts
    # instead of android/settings.gradle.kts.
    Push-Location android
    try {
        # Gradle prints benign deprecation warnings to stderr
        # (android.builtInKotlin / android.newDsl in gradle.properties).
        # This script sets $ErrorActionPreference='Stop', which turns
        # the first stderr write from a native command into a
        # terminating error â€” so the Gradle call runs with the
        # preference relaxed to 'Continue' and only the exit code
        # decides success (checked below). Merging stderr with 2>&1
        # does NOT work around this in Windows PowerShell 5.1.
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            & .\gradlew.bat assembleProductionRelease -PallowDebugSigning
        } finally {
            $ErrorActionPreference = $prevEAP
        }
        if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
    } finally {
        Pop-Location
    }

    Write-Host 'STEP 6: stage'
    $apk = 'build\app\outputs\flutter-apk\app-production-release.apk'
    $staged = 'C:\Users\tonyj\ZebraGuardian-builds\zebra-guardian-1.1.0+33.apk'
    Copy-Item $apk $staged -Force
    Get-Item $staged | Select-Object Length
    Get-FileHash $staged -Algorithm SHA256

    Write-Host 'STEP 7: verify version and signing'
    $bt = 'C:\Users\tonyj\AppData\Local\Android\Sdk\build-tools\37.0.0'
    & "$bt\aapt.exe" dump badging $staged | Select-String 'versionCode|versionName'
    & "$bt\apksigner.bat" verify --print-certs $staged

    Write-Host 'DONE: build +33 staged.'
} finally {
    if ($parked -and (Test-Path android\key.properties.parked)) {
        Move-Item android\key.properties.parked android\key.properties -Force
        Write-Host 'key.properties restored'
    }
}





