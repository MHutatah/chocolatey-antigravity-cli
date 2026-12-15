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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.31-6688508300099584/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = 'E9F3D0AF2140893A09CE23D8D636B40CE84602FDD8DAE3A678F3322A5639AB7D9ADD53BEB5D0E9B864CD78B1EF77135635992EC8F380D022053D8899363DB2B6'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.31-6688508300099584/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = '3908C615D207CADE5A119D94C91DFD00DE7E23013FFFA5FC7892911991DE0FE9A24BD4B0A68A191FDF0CC510D44EB03DFD1DDD801973EE62BC5218986782A65F'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
