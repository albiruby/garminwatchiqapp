# Minimizes the Connect IQ SDK terminal if it is opened by the toolchain.
# The simulator window is left alone. Other terminals are not touched.
if (-not ("WinMinSdk" -as [type])) {
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class WinMinSdk {
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
}
"@
}

function Minimize-SdkTerminal {
    $cb = [WinMinSdk+EnumProc]{
        param($h, $l)
        if ([WinMinSdk]::IsWindowVisible($h)) {
            $t = New-Object System.Text.StringBuilder 512
            [WinMinSdk]::GetWindowText($h, $t, 512) | Out-Null
            $s = $t.ToString()
            if ($s -like '*ConnectIQ\Sdks*' -or $s -like '*connectiq-sdk*') {
                [WinMinSdk]::ShowWindow($h, 6) | Out-Null
            }
        }
        return $true
    }
    [WinMinSdk]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
}
