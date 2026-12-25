#!/usr/bin/env python3
"""Original artwork generator for the Atelier Seven sample gallery.

Every image is an original abstract composition drawn from basic shapes.
Provenance: created locally for this trial (2026-12-25); no external assets.
Run: python3 tools/assets/make_artwork.py
"""
import pathlib, math

OUT = pathlib.Path(__file__).resolve().parents[2] / "Resources" / "artwork"
OUT.mkdir(parents=True, exist_ok=True)
W, H = 640, 480


def svg(name, body, bg):
    doc = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" '
           f'viewBox="0 0 {W} {H}">\n<rect width="{W}" height="{H}" fill="{bg}"/>\n'
           f'{body}\n</svg>\n')
    (OUT / name).write_text(doc, encoding="utf-8")


# 1. Tidal Memory — indigo sea, cream moon, three rising swells
svg("tidal.svg", '''
<circle cx="470" cy="120" r="64" fill="#F2E6C9" opacity="0.92"/>
<path d="M0 300 C 120 250, 220 250, 340 300 S 560 350, 640 300 L640 480 L0 480 Z" fill="#1D5B79"/>
<path d="M0 340 C 130 290, 250 300, 360 340 S 560 380, 640 340 L640 480 L0 480 Z" fill="#2E8C8C"/>
<path d="M0 390 C 150 350, 270 370, 400 400 S 580 420, 640 395 L640 480 L0 480 Z" fill="#7FC8B8"/>
<path d="M60 250 C 130 235, 200 238, 260 250" stroke="#F2E6C9" stroke-width="7" fill="none" stroke-linecap="round"/>
''', "#0E2A47")

# 2. Low Tide, Station IV — sand bars and stranded pools
svg("lowtide.svg", '''
<rect y="210" width="640" height="70" fill="#D9C39A"/>
<rect y="280" width="640" height="80" fill="#B7A683"/>
<rect y="360" width="640" height="120" fill="#8A7B60"/>
<ellipse cx="160" cy="380" rx="120" ry="20" fill="#6FAEB0"/>
<ellipse cx="470" cy="420" rx="150" ry="24" fill="#5E9FA6"/>
<ellipse cx="500" cy="240" rx="90" ry="14" fill="#7BBFC0"/>
<circle cx="115" cy="95" r="52" fill="#F4EDDC"/>
<path d="M0 80 C 120 40, 230 70, 320 55 S 520 30, 640 70" stroke="#C96F45" stroke-width="6" fill="none"/>
''', "#EDE3CE")

# 3. The Garden Remembers — burgundy field, olive leaves, thread grid
leaves = "".join(
    f'<ellipse cx="{90 + i * 95}" cy="{300 + 34 * math.sin(i * 1.3)}" rx="54" ry="26" '
    f'fill="{["#5E6B3A", "#7C8A4C", "#4C5A30"][i % 3]}" transform="rotate({-24 + i * 11} {90 + i * 95} {300 + 34 * math.sin(i * 1.3)})"/>'
    for i in range(6))
svg("garden.svg", f'''
<rect x="0" y="0" width="640" height="120" fill="#6E1F2E"/>
{leaves}
<path d="M40 440 C 180 340, 300 400, 420 330 S 580 300, 620 220" stroke="#E8B9A0" stroke-width="4" fill="none" stroke-dasharray="10 9"/>
<circle cx="210" cy="180" r="42" fill="#E8B9A0" opacity="0.85"/>
<circle cx="345" cy="205" r="26" fill="#F1D3BF" opacity="0.75"/>
''', "#8E2F3C")

# 4. Night Orchard — plum night, gold fruit, dark trunks
trunks = "".join(
    f'<rect x="{70 + i * 120}" y="240" width="16" height="240" fill="#2A1726"/>'
    f'<path d="M{78 + i * 120} 300 C {40 + i * 120} 250, {30 + i * 120} 220, {58 + i * 120} 190" stroke="#2A1726" stroke-width="10" fill="none"/>'
    f'<path d="M{78 + i * 120} 310 C {120 + i * 120} 260, {130 + i * 120} 230, {104 + i * 120} 200" stroke="#2A1726" stroke-width="10" fill="none"/>'
    f'<circle cx="{58 + i * 120}" cy="185" r="17" fill="#E9B949"/>'
    f'<circle cx="{110 + i * 120}" cy="205" r="15" fill="#D9973B"/>'
    for i in range(4))
svg("nightorchard.svg", trunks + '''
<circle cx="560" cy="90" r="50" fill="#F4E9C7" opacity="0.9"/>
<circle cx="90" cy="70" r="4" fill="#F4E9C7"/><circle cx="150" cy="110" r="3" fill="#F4E9C7"/>
<circle cx="300" cy="60" r="4" fill="#F4E9C7"/><circle cx="410" cy="120" r="3" fill="#F4E9C7"/>
''', "#3A1E35")

# 5. Glacier Field Notes — ice geometry and survey marks
svg("glacier.svg", '''
<polygon points="0,480 0,300 150,120 300,480" fill="#BFD9E2"/>
<polygon points="160,480 330,150 470,480" fill="#E6F1F3"/>
<polygon points="360,480 520,220 640,480" fill="#9CC3D4"/>
<polygon points="330,150 370,230 300,250" fill="#F4FAFB"/>
<path d="M0 420 L640 420" stroke="#3C5A6B" stroke-width="3"/>
<path d="M60 420 L60 440 M180 420 L180 440 M300 420 L300 440 M420 420 L420 440 M540 420 L540 440" stroke="#3C5A6B" stroke-width="3"/>
<circle cx="520" cy="86" r="34" fill="none" stroke="#3C5A6B" stroke-width="3"/>
<path d="M520 60 L520 112 M494 86 L546 86" stroke="#3C5A6B" stroke-width="3"/>
''', "#7FAEC4")

# 6. Aurora Archive — ribbon bands over a night horizon
svg("aurora.svg", '''
<path d="M-20 250 C 140 80, 260 320, 400 150 S 620 200, 680 90" stroke="#57C7A5" stroke-width="46" fill="none" opacity="0.72" stroke-linecap="round"/>
<path d="M-20 300 C 160 140, 300 360, 430 210 S 620 250, 680 150" stroke="#8E7BE0" stroke-width="30" fill="none" opacity="0.66" stroke-linecap="round"/>
<path d="M-20 340 C 160 200, 300 410, 440 280 S 630 300, 680 220" stroke="#F1C77A" stroke-width="14" fill="none" opacity="0.7" stroke-linecap="round"/>
<polygon points="0,480 0,400 90,360 180,410 280,350 400,405 500,365 640,420 640,480" fill="#0B1A2A"/>
<circle cx="90" cy="90" r="3" fill="#F5F1E6"/><circle cx="200" cy="60" r="3" fill="#F5F1E6"/>
<circle cx="330" cy="100" r="3" fill="#F5F1E6"/><circle cx="520" cy="70" r="3" fill="#F5F1E6"/>
''', "#12263B")

print("wrote", sorted(p.name for p in OUT.glob("*.svg")))
