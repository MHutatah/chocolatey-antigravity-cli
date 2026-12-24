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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.4-4620199824064512/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = '341F64047DC01D631FF023AF9F739989812CD476F9D5137E1E986A286154308F57FDF298B05FE659DB6FB5D92CC0CDE8EF722DB683BCE0FC1A2C5F8F05A6AB2D'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.4-4620199824064512/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = '23A63AC81EAC53B55B62F41638B684A38C80A961A875999E71A14279E6E338582264A270C1FA09871006522839C3AF8DD1E22A980F14E6E6728C90FCED14BB2C'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
