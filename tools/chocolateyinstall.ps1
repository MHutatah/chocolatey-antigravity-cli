$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Antigravity CLI is a single portable native exe, downloaded directly from
# Google's official public storage bucket (storage.googleapis.com/antigravity-public).
# The SHA512 checksums below are computed from those exact official binaries.
# See tools\VERIFICATION.txt for how to reproduce them.

$packageArgs = @{
    packageName  = 'antigravity-cli'
    fileFullPath = Join-Path $toolsDir 'agy.exe'
    checksumType = 'sha512'
}

switch ($env:PROCESSOR_ARCHITECTURE) {
    'ARM64' {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.20-6722198040346624/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = 'AD77171FAA9B01395535D38FAB0CAAA2917BB7811FCCB4BABE91150A5C68E27653C6E99B1949C82D3FB03B7F6E736D24CEB471C03E12F9623C5452FBF32B9B3C'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.20-6722198040346624/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = '6211AFAF34960EF8B25650297D160362E1CC3FDAB13747F84DA1C33F32869A44165666F3FDBF813DC11796FCB9BBE7F7C0EAC43D1CCEE535BCE86B95D0AD3FC5'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
