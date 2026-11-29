# Builds the signed Connect IQ store package for every product in manifest.xml.
# Usage: .\tools\package.ps1
#        .\tools\package.ps1 -Version 1.1.1
param(
    [string]$Version = "1.1.0",
    [string]$Key = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der"
)
$ErrorActionPreference = "Stop"
$proj = Resolve-Path (Join-Path $PSScriptRoot "..")
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
$manifest = Join-Path $proj "manifest.xml"

# Never ship a preview build: Preview.ON seeds demo data and disables saving.
$preview = Get-Content (Join-Path $proj "source\Preview.mc") -Raw
if ($preview -notmatch "const ON = false") {
    throw "Preview.ON is not false. Refusing to package a preview build."
}

$count = (Select-String -Path $manifest -Pattern 'iq:product id="' -AllMatches).Matches.Count
$out = Join-Path $proj "bin\MushroomTales-v$Version-$($count)devices.iq"
if (-not (Test-Path $Key)) { throw "Signing key not found: $Key" }
& "$sdk\bin\monkeyc.bat" -e -r -f (Join-Path $proj "monkey.jungle") `
    -o $out -y $Key -w
if ($LASTEXITCODE -ne 0) { throw "Package build failed" }
$f = Get-Item $out
"signed {0} ({1:N0} bytes, {2} devices)" -f $f.FullName, $f.Length, $count
