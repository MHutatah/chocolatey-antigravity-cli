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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.6-5246849309868032/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = '6C1CF8FF0CC304CF70DAB97436275A5B61CF8B1D4CACA8A943780278C897633C42BF29B19435B586A0DCD821CA941D963FBB5C8D96AB89CBA927047C14EB3B48'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.6-5246849309868032/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = 'D523075EB4D32D77123586EDE7F22D1D806977F969CE946B13233463A182AC24A8530E1C5E320192FB5DB1845870A292454ECA1788B095656FD32D7AF5026F1B'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
