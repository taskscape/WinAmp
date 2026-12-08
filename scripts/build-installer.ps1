# ============================================================================
# build-installer.ps1 - compile the Inno Setup installer for the x64 build.
#
# Runs ISCC.exe against installer\Winamp.iss, which packages the staged
# release payload from Build\Winamp_x64_Release (see build-winamp.ps1).
# The installer version is read from the built winamp.exe, so run
# scripts\build-winamp.ps1 -Platform x64 -Configuration Release first if
# the payload is missing or stale.
#
# Usage:
#   .\scripts\build-installer.ps1                       # default payload
#   .\scripts\build-installer.ps1 -PayloadDir <path>    # custom payload
#
# Output:        Build\installer\Winamp-<version>-x64-Setup.exe
# ============================================================================

[CmdletBinding()]
param(
    # Payload directory to package. Defaults to the staged x64 Release build.
    [string]$PayloadDir
)

$ErrorActionPreference = 'Stop'

$scriptsDir = $PSScriptRoot
$defaultPayloadDir = Join-Path $scriptsDir '..\Build\Winamp_x64_Release'
if (-not $PayloadDir) {
    $PayloadDir = $defaultPayloadDir
}

$issFile = Join-Path $scriptsDir '..\installer\Winamp.iss'
if (-not (Test-Path $issFile)) {
    throw "Installer script not found: $issFile"
}
if (-not (Test-Path (Join-Path $PayloadDir 'winamp.exe'))) {
    throw "Winamp payload not found at '$PayloadDir'. Run scripts\build-winamp.ps1 -Platform x64 -Configuration Release first."
}

# Locate ISCC.exe (Inno Setup 6 command-line compiler).
$iscc = @(
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $iscc) {
    throw "Inno Setup 6 not found. Install it from https://www.innosetup.com/ or add ISCC.exe to PATH."
}

Write-Host ""
Write-Host "==========================================================================" -ForegroundColor Cyan
Write-Host " Building Winamp x64 installer" -ForegroundColor Cyan
Write-Host "==========================================================================" -ForegroundColor Cyan

# Pass the payload location through as a preprocessor define so it can
# override the default baked into the .iss. Arguments are passed WITHOUT
# embedded quotes: PowerShell 5.1 and 7.x disagree on escaping literal quote
# characters (pwsh escapes them, producing invalid paths that ISCC fails on
# with a localized "filename, directory name, or volume label syntax is
# incorrect" error). Both editions auto-quote arguments that contain spaces,
# which is all ISCC needs.
$isccArgs = @($issFile)
if ($PayloadDir -ne $defaultPayloadDir) {
    $isccArgs += "/DPayloadDir=$PayloadDir"
}

& $iscc @isccArgs
if ($LASTEXITCODE -ne 0) {
    Write-Host " ... installer FAILED - see ISCC output above" -ForegroundColor Red
    exit $LASTEXITCODE
}

$setupExe = Get-ChildItem (Join-Path $scriptsDir '..\Build\installer') -Filter 'Winamp-*-x64-Setup.exe' |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1

Write-Host " ... installer OK" -ForegroundColor Green
if ($setupExe) {
    Write-Host " Setup program: $($setupExe.FullName) ($([math]::Round($setupExe.Length / 1MB, 1)) MB)" -ForegroundColor Green
}
