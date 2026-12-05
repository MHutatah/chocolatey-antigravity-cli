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
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.25-4542227695927296/windows-arm/cli_windows_arm64.exe'
        $packageArgs.checksum = 'C8483184C71401B8DD8AFF99E4FA5CEFE0B927CC0CAE5E872A023CA2628ED6E6D886F1884A307DAB6E824C4CD4DBE01A36176135D72AEBED717D48DA15F1D401'
    }
    default {
        $packageArgs.url      = 'https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.25-4542227695927296/windows-x64/cli_windows_x64.exe'
        $packageArgs.checksum = 'E1FED5A7E87A1235822A3714F898481BFFA0597BE98FA72BC6B1FCE7E31930DAF1B0D47C1D6BA949202D8853862551B3C9AB382D7C935A7AF0E1D0BBC646F2E5'
    }
}

Get-ChocolateyWebFile @packageArgs

# Register exactly one shim named 'agy'. The .ignore stops Chocolatey's
# auto-shimmer from creating a second shim for the same binary;
# chocolateyUninstall.ps1 removes this shim on uninstall (Uninstall-BinFile).
New-Item -ItemType File -Path "$($packageArgs.fileFullPath).ignore" -Force | Out-Null
Install-BinFile -Name 'agy' -Path $packageArgs.fileFullPath

Write-Host "Installed Antigravity CLI (command: agy)."
