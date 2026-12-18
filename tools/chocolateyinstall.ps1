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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.0-6289397793030144/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = '134D9EDF4015079A233DD36B50B676B82A331D3ABD8D97B7AFDB98B830B9F85541AE1FD026D55D442E48872F122A3AED4CA6A831FEBAB636AE8A95CA3E721A22'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.0-6289397793030144/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = '46EE993D922181586014B1A216A3463FD7FAB42E6D13403BD3A6211472284BA4ECF61BB6C7D26AA3FA1C5F885A2FCFB1E5C27E6886800A86A5CA782D3881D130'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
