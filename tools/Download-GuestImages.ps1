[CmdletBinding()]
param(
    [string]$SdkRoot = "",
    [string]$OutputDirectory = (Join-Path $env:USERPROFILE "Downloads\WearOS-iPhone-guest-images"),
    [ValidateRange(0, 3)]
    [int]$Channel = 0,
    [switch]$CreateTransferArchives
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($SdkRoot)) {
    if (-not [string]::IsNullOrWhiteSpace($env:ANDROID_SDK_ROOT)) {
        $SdkRoot = $env:ANDROID_SDK_ROOT
    } elseif (-not [string]::IsNullOrWhiteSpace($env:ANDROID_HOME)) {
        $SdkRoot = $env:ANDROID_HOME
    } else {
        $SdkRoot = Join-Path $env:LOCALAPPDATA "Android\Sdk"
    }
}

$SdkRoot = [System.IO.Path]::GetFullPath($SdkRoot)
if (-not (Test-Path -LiteralPath $SdkRoot -PathType Container)) {
    throw "Android SDK directory not found: $SdkRoot. Install Android Studio / Android SDK first, or pass -SdkRoot."
}

$sdkManager = Join-Path $SdkRoot "cmdline-tools\latest\bin\sdkmanager.bat"
if (-not (Test-Path -LiteralPath $sdkManager -PathType Leaf)) {
    $cmdlineTools = Join-Path $SdkRoot "cmdline-tools"
    $sdkManager = Get-ChildItem -LiteralPath $cmdlineTools -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending |
        ForEach-Object { Join-Path $_.FullName "bin\sdkmanager.bat" } |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
        Select-Object -First 1
}
if (-not $sdkManager) {
    throw "sdkmanager.bat was not found. In Android Studio, install Android SDK Command-line Tools (latest)."
}

Write-Host "SDK: $SdkRoot"
Write-Host "Reading available ARM64 system images (SDK channel $Channel)..."
$listText = (& $sdkManager --list "--channel=$Channel" "--sdk_root=$SdkRoot" 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0) {
    throw "sdkmanager --list failed. Check Java / Android SDK installation."
}

$androidMatches = [regex]::Matches($listText, '(?m)^\s*(system-images;android-([0-9]+(?:\.[0-9]+)*(?:-[A-Za-z0-9._-]+)?);(google_apis(?:_playstore)?(?:_ps16k)?|default);arm64-v8a)\s+\|')
$wearMatches = [regex]::Matches($listText, '(?m)^\s*(system-images;android-([0-9]+(?:\.[0-9]+)*(?:-[A-Za-z0-9._-]+)?);(android-wear-signed|android-wear);arm64-v8a)\s+\|')

$androidCandidates = foreach ($m in $androidMatches) {
    [pscustomobject]@{ Package = $m.Groups[1].Value; Api = $m.Groups[2].Value; Variant = $m.Groups[3].Value }
}
$wearCandidates = foreach ($m in $wearMatches) {
    [pscustomobject]@{ Package = $m.Groups[1].Value; Api = $m.Groups[2].Value; Variant = $m.Groups[3].Value }
}

if (-not $androidCandidates) {
    throw "No ARM64 Android google_apis/default image was listed by sdkmanager for channel $Channel."
}
if (-not $wearCandidates) {
    throw "No ARM64 Wear OS image was listed by sdkmanager for channel $Channel. Try -Channel 3 and update Android SDK Command-line Tools."
}

$androidImage = $androidCandidates |
    Sort-Object @{ Expression = { [double]($_.Api -replace '-.*$', '') }; Descending = $true }, @{ Expression = { if ($_.Variant -like "google_apis*") { 1 } else { 0 } }; Descending = $true } |
    Select-Object -First 1
$wearImage = $wearCandidates |
    Sort-Object @{ Expression = { [double]($_.Api -replace '-.*$', '') }; Descending = $true }, @{ Expression = { if ($_.Variant -eq "android-wear-signed") { 1 } else { 0 } }; Descending = $true } |
    Select-Object -First 1

Write-Host ""
Write-Host "Selected images:"
Write-Host "  Android: $($androidImage.Package)"
Write-Host "  Wear OS: $($wearImage.Package)"
Write-Host ""
Write-Host "The SDK Manager may ask you to review and accept Google's Android SDK licenses."
& $sdkManager --licenses "--sdk_root=$SdkRoot"
if ($LASTEXITCODE -ne 0) {
    throw "SDK license step did not complete successfully."
}

Write-Host "Downloading the two ARM64 system images..."
& $sdkManager "--channel=$Channel" "--sdk_root=$SdkRoot" $androidImage.Package $wearImage.Package
if ($LASTEXITCODE -ne 0) {
    throw "sdkmanager failed while installing the system images."
}

$androidPath = Join-Path $SdkRoot ("system-images\android-{0}\{1}\arm64-v8a" -f $androidImage.Api, $androidImage.Variant)
$wearPath = Join-Path $SdkRoot ("system-images\android-{0}\{1}\arm64-v8a" -f $wearImage.Api, $wearImage.Variant)

foreach ($path in @($androidPath, $wearPath)) {
    if (-not (Test-Path -LiteralPath $path -PathType Container)) {
        throw "The package installation completed, but the expected image directory is missing: $path"
    }
}

New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$androidArchive = $null
$wearArchive = $null
if ($CreateTransferArchives) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $androidArchive = Join-Path $OutputDirectory ("Android-API-{0}-arm64-v8a.zip" -f $androidImage.Api)
    $wearArchive = Join-Path $OutputDirectory ("WearOS-API-{0}-arm64-v8a.zip" -f $wearImage.Api)

    foreach ($archive in @($androidArchive, $wearArchive)) {
        if (Test-Path -LiteralPath $archive) {
            Remove-Item -LiteralPath $archive -Force
        }
    }

    Write-Host "Creating transfer archive for Android image..."
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $androidPath,
        $androidArchive,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $false
    )
    Write-Host "Creating transfer archive for Wear OS image..."
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $wearPath,
        $wearArchive,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $false
    )
}

$manifest = [ordered]@{
    generatedUtc = [DateTime]::UtcNow.ToString("o")
    architecture = "arm64-v8a"
    android = [ordered]@{ package = $androidImage.Package; api = $androidImage.Api; sdkDirectory = $androidPath }
    wearOs = [ordered]@{ package = $wearImage.Package; api = $wearImage.Api; sdkDirectory = $wearPath }
    transferArchives = [ordered]@{ android = $androidArchive; wearOs = $wearArchive }
    note = "Android SDK AVD system-image packages; not standalone bootable QEMU disk images."
}
$manifestPath = Join-Path $OutputDirectory "guest-images.json"
$manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestPath -Encoding UTF8

Write-Host ""
Write-Host "Both ARM64 image packages are installed."
Write-Host "Manifest: $manifestPath"
Write-Host "Android files: $androidPath"
Write-Host "Wear OS files: $wearPath"
if ($CreateTransferArchives) {
    Write-Host "Android transfer ZIP: $androidArchive"
    Write-Host "Wear OS transfer ZIP: $wearArchive"
}
Write-Host ""
Write-Host "Important: downloading images is not the same as booting them."
Write-Host "The iOS app still needs a compatible QEMU/Android-Emulator runtime and boot integration."
