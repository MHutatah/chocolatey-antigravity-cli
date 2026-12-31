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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.7-6098544143237120/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = '993EC08F5E94B532322A163F1CE8EA65C94D8329D0AA5265E27DB668D4E8D92362328C21279F60BC1DFB30D913DE496969889E76B9F78C83CB2D7C78164A5F9F'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.7-6098544143237120/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = '59BCD55817B88E2A499E709EE45AAFE8FCD79E29F5F81C160CCF292E1229E027E25923E715B7B53AC0453B1B8580A5E7EA7312BA5C6455A3018CD072D7E9F11A'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
