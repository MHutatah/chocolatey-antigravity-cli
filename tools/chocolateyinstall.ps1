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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.19-4821414830800896/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = 'C0D8B034DC010B598139B301E7FEC9F665538F08DA6AF3E8FA0868FB1F4FFCBE937D4E5BC6BB25D9F23B29908BC74CB444A10598B4021D1A0267BE0467BEE9C0'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.19-4821414830800896/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = '122CE5ED90A0F0EC8A87FD3383E167BA4AB39AFEB40ED8A302393F5DA74C62883D915EFA9FE8071EB2F00B37A1384354225B230FF345FAC8D9D5BF70983CE1B8'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
