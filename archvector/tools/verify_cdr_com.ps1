# Opens a .cdr file saved by ARchVEctor in CorelDRAW through COM and prints what CorelDRAW sees:
# pages, layers, objects, groups, curve node counts and names, so they can be compared with the drawing.
#
# THIS SCRIPT STARTS CORELDRAW. It was written for the owner to run; ARchVEctor's own checks never run it.
# Until it has been run and its output compared, the CorelDRAW round trip is NOT verified.
#
# Usage:
#   archvector.exe --write-cdr-sample sample.cdr       (or save any drawing as .cdr from ARchVEctor)
#   powershell -NoProfile -File tools\verify_cdr_com.ps1 -Path sample.cdr [-Visible] [-Out result.txt]
#
# What the sample should show (see the self-test): 2 pages; page 1 has 2 layers, the first with a group of 2
# rectangles, an ellipse, a 5-corner polygon and a 3-node curve, the second with 1 rectangle; page 2 has 1 rectangle.
# Object names are NOT stored in the .cdr files this program writes (the writer has no place for them), so
# CorelDRAW shows its own default names. The text object of the sample is not written.
param(
    [Parameter(Mandatory = $true)][string]$Path,
    [switch]$Visible,
    [string]$Out
)
$ErrorActionPreference = 'Stop'
$full = (Resolve-Path -LiteralPath $Path).Path
$lines = New-Object System.Collections.Generic.List[string]
function Say([string]$s) { $lines.Add($s); Write-Host $s }

# The names CorelDRAW documents for cdrShapeType; shown next to the number so a wrong guess here cannot hide a mismatch.
$typeNames = @{ 0 = 'none'; 1 = 'rectangle'; 2 = 'ellipse'; 3 = 'curve'; 4 = 'polygon'; 5 = 'bitmap'; 6 = 'text'; 7 = 'guideline'; 8 = 'group' }

# If CorelDRAW is already running, this attaches to it and must not close it afterwards.
$wasRunning = [bool](Get-Process -Name 'CorelDRW' -ErrorAction SilentlyContinue)
$app = New-Object -ComObject CorelDRAW.Application
$app.Visible = [bool]$Visible
$doc = $null
$counts = @{ shapes = 0; groups = 0 }

function Walk($shapes, [int]$depth) {
    foreach ($s in $shapes) {
        $t = [int]$s.Type
        $label = if ($typeNames.ContainsKey($t)) { $typeNames[$t] } else { "type $t" }
        $extra = ''
        if ($t -eq 3) {
            try { $extra = ', nodes=' + $s.Curve.Nodes.Count } catch { $extra = ', nodes=?' }
        }
        $script:counts.shapes++
        if ($t -eq 8) { $script:counts.groups++ }
        Say (('  ' * $depth) + "- $label '$($s.Name)'$extra")
        if ($t -eq 8) { Walk $s.Shapes ($depth + 1) }
    }
}

try {
    $doc = $app.OpenDocument($full)
    Say "File: $full"
    Say "Pages: $($doc.Pages.Count)"
    $i = 0
    foreach ($page in $doc.Pages) {
        $i++
        Say "Page $i '$($page.Name)': size $($page.SizeWidth) x $($page.SizeHeight) (document unit code $($doc.Unit)), layers: $($page.Layers.Count)"
        foreach ($layer in $page.Layers) {
            Say "  Layer '$($layer.Name)': shapes $($layer.Shapes.Count)"
            Walk $layer.Shapes 2
        }
    }
    Say "Totals: shapes (all levels) = $($counts.shapes), groups = $($counts.groups)"
}
finally {
    if ($doc) { $doc.Close() }
    if (-not $wasRunning) { $app.Quit() }
    if ($Out) { $lines | Set-Content -LiteralPath $Out -Encoding utf8 }
}
