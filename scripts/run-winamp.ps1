# ============================================================================
# run-winamp.ps1 - run the Release build of the Winamp desktop client.
#
# Launches winamp.exe from Build\Winamp_x64_Release (or Build\Winamp_Win32_Release
# with -Platform x86). If the executable is missing, build it first with
# scripts\build-winamp.ps1.
#
# Usage:
#   .\scripts\run-winamp.ps1                  # run the x64 Release build
#   .\scripts\run-winamp.ps1 -Platform x86    # run the x86 (Win32) Release build
#   .\scripts\run-winamp.ps1 -Arguments "C:\Music\song.mp3"
# ============================================================================

[CmdletBinding()]
param(
    # Platform of the release build to run.
    [ValidateSet('x86', 'x64')]
    [string]$Platform = 'x64',

    # Optional arguments passed through to winamp.exe (e.g. a file to play).
    [string[]]$Arguments = @(),

    # Pass this switch to rebuild before launching when the exe is missing.
    [switch]$BuildIfMissing
)

$ErrorActionPreference = 'Stop'

$scriptsDir = Split-Path -Parent $PSScriptRoot
$buildConfig = $Platform.ToLowerInvariant()
$exe = Join-Path $scriptsDir "Build\Winamp_${buildConfig}_Release\winamp.exe"

if (-not (Test-Path $exe)) {
    if ($BuildIfMissing) {
        Write-Host "winamp.exe not found - building the Release configuration first..." -ForegroundColor Yellow
        & (Join-Path $PSScriptRoot 'build-winamp.ps1') -Platform $Platform -Configuration Release
        if ($LASTEXITCODE -ne 0) {
            throw "Build failed; cannot run winamp.exe."
        }
    }
    if (-not (Test-Path $exe)) {
        throw "Release build not found: $exe`nBuild it first with: .\scripts\build-winamp.ps1 -Platform $Platform -Configuration Release"
    }
}

Write-Host "Starting $exe"
if ($Arguments.Count -gt 0) {
    & $exe @Arguments
}
else {
    & $exe
}
