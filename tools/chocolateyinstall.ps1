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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.21-6662629461196800/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = 'AA3FAC4A1693144EC90F98E771ED993D8781F3FD902EC97B299386D02A6212AEB9B7AD20021BBAF316C73D24959695B572FA236EF28590503CD87A2BB76D5308'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.21-6662629461196800/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = '39731149B54EEC4C838E4786EDCF3461B33AB686A76485ACAE328B06F4FADF1C9F95B82C8F7711B7C00B14768E8B411A30ADE029E432E89925FCE5F1D8720E91'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
