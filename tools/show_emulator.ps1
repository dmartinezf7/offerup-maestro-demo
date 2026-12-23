# Brings the Android emulator window on screen: centred, sized to fit the screen height, in front.
Add-Type @'
using System; using System.Runtime.InteropServices;
public class EmuWin {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
}
'@
Add-Type -AssemblyName System.Windows.Forms
$h = [IntPtr]::Zero
for ($i = 0; $i -lt 30 -and $h -eq [IntPtr]::Zero; $i++) {
  $p = Get-Process qemu-system* -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
  if ($p) { $h = $p.MainWindowHandle } else { Start-Sleep 1 }
}
if ($h -eq [IntPtr]::Zero) { Write-Host "  (emulator window not found)"; exit 0 }
$r = New-Object EmuWin+RECT; [EmuWin]::GetWindowRect($h, [ref]$r) | Out-Null
$wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$newH = [Math]::Min($r.B - $r.T, $wa.Height - 16)
$newW = [int](($r.R - $r.L) * $newH / ($r.B - $r.T))
$x = $wa.X + [int](($wa.Width - $newW) / 2); $y = $wa.Y + 8
[EmuWin]::ShowWindow($h, 9) | Out-Null
[EmuWin]::SetWindowPos($h, [IntPtr]::Zero, $x, $y, $newW, $newH, 0x0040) | Out-Null
[EmuWin]::SetForegroundWindow($h) | Out-Null
