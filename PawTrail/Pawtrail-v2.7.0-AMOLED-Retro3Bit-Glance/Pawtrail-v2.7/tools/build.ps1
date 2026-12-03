# Builds PAWTRAIL v2.7.0 for every active product in manifest.xml.
#   build.ps1                  build every installed device into bin\
#   build.ps1 -Only fr165      build one or more devices
param(
    [switch]$Export,
    [string]$Version = "2.7.0",
    [string[]]$Only = @(),
    [string]$Key = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der"
)
$ErrorActionPreference = "Continue"
$proj = Resolve-Path (Join-Path $PSScriptRoot "..")
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
$bin = Join-Path $proj "bin"
New-Item -ItemType Directory -Force $bin | Out-Null
$jungle = Join-Path $proj "monkey.jungle"

# The Monkey C compiler rejects a UTF-8 BOM at the start of a source file.
Get-ChildItem (Join-Path $proj "source") -Recurse -Filter *.mc | ForEach-Object {
    $b = [System.IO.File]::ReadAllBytes($_.FullName)
    if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {
        throw "UTF-8 BOM in $($_.FullName)"
    }
}

if ($Export) {
    $out = Join-Path $bin "Pawtrail-$Version.iq"
    & "$sdk\bin\monkeyc.bat" -e -r -f $jungle -o $out -y $Key -w
    if ($LASTEXITCODE -ne 0) { throw "Export failed" }
    Write-Host "OK $out"
    exit 0
}

function Invoke-Build($dev, $out) {
    $log = & "$sdk\bin\monkeyc.bat" -f $jungle -d $dev -o $out -y $Key -w 2>&1 | Out-String
    $log | Out-File -FilePath (Join-Path $bin ("build-" + $dev + ".log")) -Encoding utf8
    if ($log -notmatch 'BUILD SUCCESSFUL') {
        Write-Host (($log -split "`n" | Where-Object { $_ -match 'ERROR|error:' }) -join "`n")
        throw "Build failed for $dev"
    }
}

$manifestText = Get-Content (Join-Path $proj "manifest.xml") -Raw
$manifestText = [regex]::Replace($manifestText, '(?s)<!--.*?-->', '')
$devices = [regex]::Matches($manifestText, 'iq:product id="([^"]+)"') |
    ForEach-Object { $_.Groups[1].Value }
if ($Only.Count -gt 0) { $devices = $Only }
foreach ($d in $devices) {
    if (-not (Test-Path "$env:APPDATA\Garmin\ConnectIQ\Devices\$d\compiler.json")) {
        Write-Host "SKIP $d (device definition not installed)"
        continue
    }
    Invoke-Build $d (Join-Path $bin "Pawtrail-$d.prg")
    Write-Host "OK $d"
}
