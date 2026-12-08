"""Writes assets/brand/svg/splash-backdrop.svg (our own artwork, brand palette). Run: python -I tools/gen_splash_svg.py
Theme: archaeological drawing board: millimetre paper, a Greek-key band, a Bezier curve with anchor nodes."""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 640, 340

# stepped Greek key (fret) band along the bottom edge: 24 px per unit, 12 px high
y0 = H - 24
key = []
for i in range(0, W // 24 + 1):
    x = i * 24
    key.append(f"M{x} {y0+12}V{y0}H{x+14}V{y0+9}H{x+5}V{y0+4}H{x+9}")
meander = "".join(key)

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">
<defs>
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#0d1118"/><stop offset="1" stop-color="#080a0f"/></linearGradient>
<radialGradient id="glow" cx="150" cy="170" r="250" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#ff7100" stop-opacity=".30"/><stop offset=".45" stop-color="#7a3a14" stop-opacity=".16"/><stop offset="1" stop-color="#0d1118" stop-opacity="0"/></radialGradient>
<linearGradient id="spec" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#00c9ff"/><stop offset=".25" stop-color="#00d09a"/><stop offset=".5" stop-color="#ffd000"/><stop offset=".75" stop-color="#ff7100"/><stop offset="1" stop-color="#e0309a"/></linearGradient>
<pattern id="mm" width="10" height="10" patternUnits="userSpaceOnUse"><path d="M10 0H0V10" fill="none" stroke="#f6f0e5" stroke-opacity=".035" stroke-width="1"/></pattern>
<pattern id="cm" width="50" height="50" patternUnits="userSpaceOnUse"><path d="M50 0H0V50" fill="none" stroke="#f6f0e5" stroke-opacity=".07" stroke-width="1"/></pattern>
</defs>
<rect width="{W}" height="{H}" fill="url(#bg)"/>
<rect width="{W}" height="{H}" fill="url(#mm)"/>
<rect width="{W}" height="{H}" fill="url(#cm)"/>
<rect width="{W}" height="{H}" fill="url(#glow)"/>
<g fill="none" stroke="#f6f0e5" stroke-opacity=".28" stroke-width="1">
<path d="M262 64C330 6 450 98 618 38"/>
<path d="M262 64L300 22M618 38L580 74" stroke-opacity=".18"/>
</g>
<g fill="#0d1118" stroke="#f6f0e5" stroke-opacity=".5" stroke-width="1.2"><rect x="257" y="59" width="10" height="10"/><rect x="613" y="33" width="10" height="10"/></g>
<g fill="#ff7100" fill-opacity=".7"><circle cx="300" cy="22" r="3.5"/><circle cx="580" cy="74" r="3.5"/></g>
<path d="{meander}" fill="none" stroke="#ff7100" stroke-opacity=".38" stroke-width="1.6" stroke-linejoin="miter"/>
<path d="M0 {y0+12}H{W}" stroke="#ff7100" stroke-opacity=".38" stroke-width="1.6"/>
</svg>
'''
out = os.path.join(ROOT, "assets/brand/svg/splash-backdrop.svg")
open(out, "w", encoding="utf-8").write(svg)
print("wrote", out, len(svg), "bytes")
