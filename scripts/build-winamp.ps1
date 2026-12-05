# ============================================================================
# build-winamp.ps1 - compile the Winamp desktop client in Debug and Release.
#
# Wraps build_with_vs2026.cmd at the repository root, which performs every
# pre-compilation step itself (vcpkg, Qt kits, QtMsBuild, libvpx/libmpg123,
# libdiscid) and then runs MSBuild. On first run the dependency setup can
# take a long time; later runs skip everything that already exists.
#
# Usage:
#   .\scripts\build-winamp.ps1                     # x86 + x64, Debug + Release
#   .\scripts\build-winamp.ps1 -Platform x64       # x64 Debug + Release only
#   .\scripts\build-winamp.ps1 -Configuration Release
#   .\scripts\build-winamp.ps1 -Platform x86 -Configuration Debug
#
# Build output:  Build\Winamp_<platform>_<config>\
# Build logs:    build_<platform>_<config>.log at the repository root
# ============================================================================

[CmdletBinding()]
param(
    # Platform to build. Defaults to both.
    [ValidateSet('x86', 'x64')]
    [string[]]$Platform = @('x86', 'x64'),

    # Configuration to build. Only Debug and Release are supported.
    [ValidateSet('Debug', 'Release')]
    [string[]]$Configuration = @('Debug', 'Release')
)

$ErrorActionPreference = 'Stop'

$scriptsDir = Split-Path -Parent $PSScriptRoot
$buildScript = Join-Path $scriptsDir 'build_with_vs2026.cmd'

if (-not (Test-Path $buildScript)) {
    throw "Build script not found: $buildScript"
}

$failed = @()

foreach ($plat in $Platform) {
    foreach ($cfg in $Configuration) {
        Write-Host ""
        Write-Host "==========================================================================" -ForegroundColor Cyan
        Write-Host " Building Winamp $cfg | $plat" -ForegroundColor Cyan
        Write-Host "==========================================================================" -ForegroundColor Cyan

        # Let cmd.exe run the .cmd batch script; it propagates the exit code.
        cmd /c "`"$buildScript`" $plat $cfg"
        if ($LASTEXITCODE -ne 0) {
            $failed += "$plat/$cfg"
            Write-Host " ... $cfg | $plat FAILED - see build_${plat}_${cfg}.log" -ForegroundColor Red
        }
        else {
            Write-Host " ... $cfg | $plat OK" -ForegroundColor Green
        }
    }
}

if ($failed.Count -gt 0) {
    throw "Build failed for: $($failed -join ', ')"
}

Write-Host ""
Write-Host "All requested builds succeeded." -ForegroundColor Green
Write-Host "Binaries are under $scriptsDir\Build\Winamp_<platform>_<configuration>\ (winamp.exe plus plugins and runtime DLLs)."
