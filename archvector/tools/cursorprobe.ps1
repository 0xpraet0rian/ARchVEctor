# Cursor probe: samples the OS cursor at ~20 Hz and logs every change.
# Output: one JSON line per change {t, x, y, handle, std, hotspot, w, h}.
# 'std' = name of the standard Windows cursor when the handle matches one, else "custom".
# Bitmaps are NOT saved: the study records WHEN a cursor appears and its size/hotspot;
# the sprites are drawn independently for ARchVEctor.
# Usage: powershell -File cursorprobe.ps1 -Seconds 60 -Out cursors.jsonl
param([int]$Seconds = 30, [string]$Out = "cursors.jsonl")
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class CP {
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int x, y; }
  [StructLayout(LayoutKind.Sequential)] public struct CURSORINFO { public int cbSize, flags; public IntPtr hCursor; public POINT pt; }
  [StructLayout(LayoutKind.Sequential)] public struct ICONINFO { public bool fIcon; public int xHotspot, yHotspot; public IntPtr hbmMask, hbmColor; }
  [StructLayout(LayoutKind.Sequential)] public struct BITMAP { public int bmType, bmWidth, bmHeight, bmWidthBytes; public short bmPlanes, bmBitsPixel; public IntPtr bmBits; }
  [DllImport("user32.dll")] public static extern bool GetCursorInfo(ref CURSORINFO p);
  [DllImport("user32.dll")] public static extern bool GetIconInfo(IntPtr h, out ICONINFO i);
  [DllImport("user32.dll")] public static extern IntPtr LoadCursor(IntPtr inst, IntPtr id);
  [DllImport("gdi32.dll")] public static extern int GetObject(IntPtr h, int n, out BITMAP b);
  [DllImport("gdi32.dll")] public static extern bool DeleteObject(IntPtr h);
}
"@
$std = @{ 32512='arrow'; 32513='ibeam'; 32514='wait'; 32515='cross'; 32516='uparrow'; 32642='size_nwse'; 32643='size_nesw'; 32644='size_we'; 32645='size_ns'; 32646='size_all'; 32648='no'; 32649='hand'; 32650='appstarting'; 32651='help' }
$map = @{}
foreach ($k in $std.Keys) { $map[[int64][CP]::LoadCursor([IntPtr]::Zero, [IntPtr]$k)] = $std[$k] }
$sw = [Diagnostics.Stopwatch]::StartNew(); $last = [int64]-1
$w = [IO.StreamWriter]::new($Out, $false)
while ($sw.Elapsed.TotalSeconds -lt $Seconds) {
  $ci = New-Object CP+CURSORINFO; $ci.cbSize = [Runtime.InteropServices.Marshal]::SizeOf($ci)
  if ([CP]::GetCursorInfo([ref]$ci) -and [int64]$ci.hCursor -ne $last) {
    $last = [int64]$ci.hCursor; $hx = 0; $hy = 0; $bw = 0; $bh = 0
    $ii = New-Object CP+ICONINFO
    if ([CP]::GetIconInfo($ci.hCursor, [ref]$ii)) {
      $hx = $ii.xHotspot; $hy = $ii.yHotspot
      $bm = New-Object CP+BITMAP
      $src = if ($ii.hbmColor -ne [IntPtr]::Zero) { $ii.hbmColor } else { $ii.hbmMask }
      if ([CP]::GetObject($src, [Runtime.InteropServices.Marshal]::SizeOf($bm), [ref]$bm) -gt 0) { $bw = $bm.bmWidth; $bh = $bm.bmHeight; if ($src -eq $ii.hbmMask) { $bh = [int]($bh / 2) } }
      if ($ii.hbmMask -ne [IntPtr]::Zero) { [void][CP]::DeleteObject($ii.hbmMask) }
      if ($ii.hbmColor -ne [IntPtr]::Zero) { [void][CP]::DeleteObject($ii.hbmColor) }
    }
    $name = if ($map.ContainsKey($last)) { $map[$last] } else { 'custom' }
    $w.WriteLine((@{ t = [math]::Round($sw.Elapsed.TotalSeconds, 2); x = $ci.pt.x; y = $ci.pt.y; handle = $last; std = $name; hotspot = @($hx, $hy); w = $bw; h = $bh } | ConvertTo-Json -Compress))
    $w.Flush()
  }
  Start-Sleep -Milliseconds 50
}
$w.Close()
