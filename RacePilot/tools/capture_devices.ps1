# Capture RacePilot data field across multiple devices in CIQ Simulator
Add-Type -AssemblyName System.Drawing

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class WinCap {
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hwnd, IntPtr hdcBlt, uint flags);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hwnd, out RECT rect);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hwnd);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
"@

$sdk = "C:\Users\ALBIREO\AppData\Roaming\Garmin\ConnectIQ\Sdks\connectiq-sdk-win-9.3.0-2026-10-20-95888f262"
$key = "C:\Users\ALBIREO\developer_key.der"
$jungle = "D:\Garmin\RacePilot\monkey.jungle"
$outDir = "D:\Garmin\RacePilot\docs\screens\v2.2.2\multi-device"

# device -> resolution label
$devices = [ordered]@{
    "instincte40mm" = "166x166"
    "fr255s"        = "218x218"
    "edge540"       = "246x322"
    "fr255"         = "260x260"
    "edge1040"      = "282x470"
    "fr165"         = "390x390"
    "fr265"         = "416x416"
    "fr965"         = "454x454"
    "edge1050"      = "480x800"
}

function Capture-Sim([string]$path) {
    $proc = Get-Process simulator -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($proc -eq $null) { Write-Host "  [capture] simulator not running"; return $false }
    $h = $proc.MainWindowHandle
    if ($h -eq [IntPtr]::Zero) { Write-Host "  [capture] no window handle"; return $false }
    $r = New-Object WinCap+RECT
    [void][WinCap]::GetWindowRect($h, [ref]$r)
    $w = $r.Right - $r.Left
    $ht = $r.Bottom - $r.Top
    if ($w -le 0 -or $ht -le 0) { Write-Host "  [capture] bad rect"; return $false }
    $bmp = New-Object System.Drawing.Bitmap($w, $ht)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $hdc = $g.GetHdc()
    [void][WinCap]::PrintWindow($h, $hdc, 2)  # PW_RENDERFULLCONTENT
    $g.ReleaseHdc($hdc)
    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    return $true
}

foreach ($dev in $devices.Keys) {
    $res = $devices[$dev]
    Write-Host "=== $dev ($res) ==="
    $prg = "D:\Garmin\RacePilot\bin\cap_$dev.prg"
    # Build
    & "$sdk\bin\monkeyc.bat" -o $prg -f $jungle -y $key -d $dev 2>&1 | Out-Null
    if (-not (Test-Path $prg)) { Write-Host "  BUILD FAILED, skip"; continue }

    # Fresh simulator
    taskkill /F /IM simulator.exe 2>$null | Out-Null
    Start-Sleep -Seconds 2
    Start-Process "$sdk\bin\simulator.exe"
    Start-Sleep -Seconds 12

    # Run data field (non-blocking)
    Start-Process "$sdk\bin\monkeydo.bat" -ArgumentList "`"$prg`" $dev"
    Start-Sleep -Seconds 9

    $out = Join-Path $outDir ("RacePilot_{0}_{1}.png" -f $dev, $res)
    if (Capture-Sim $out) { Write-Host "  saved -> $out" } else { Write-Host "  capture failed" }
    Start-Sleep -Seconds 1
}

taskkill /F /IM simulator.exe 2>$null | Out-Null
Write-Host "DONE"
