#!/usr/bin/env python3
"""Generate original layered SVG backdrops for BattleRush2D missions."""
from pathlib import Path
import math, random

ROOT = Path(__file__).resolve().parents[1] / "assets/backgrounds/missions"
ROOT.mkdir(parents=True, exist_ok=True)
LEVELS = [
    ("Desert Outpost", "#5d93a5", "#eabf79", "#ac925f", "#786247", "#4d463a", "desert"),
    ("Abandoned Warzone", "#59636d", "#bb8b69", "#756d62", "#514d48", "#34383b", "ruins"),
    ("Steelworks", "#536f83", "#b37c5a", "#58676a", "#3e4b50", "#293438", "factory"),
    ("Night Foothills", "#111c34", "#38516e", "#38465b", "#273747", "#172735", "night"),
    ("Summit Headquarters", "#382d3d", "#bf705c", "#59474c", "#403940", "#292a33", "summit"),
    ("Alpine Pass", "#6598b5", "#dfd9c7", "#869ba1", "#66777d", "#3a555e", "alpine"),
    ("Jungle River Ruins", "#28685e", "#9aba7d", "#577b5a", "#3c6148", "#294938", "jungle"),
    ("Coastal Fortress", "#478b9e", "#e2bc85", "#6e8f8a", "#64766e", "#3e5558", "coast"),
    ("Volcanic Foundry", "#382e42", "#d47c4e", "#68525a", "#493c44", "#302b35", "volcano"),
    ("Arctic Command", "#293c55", "#9eb9c7", "#738995", "#536775", "#344956", "arctic"),
]

def path(points, close=False):
    d = "M " + " L ".join(f"{x:.1f},{y:.1f}" for x,y in points)
    return d + (" Z" if close else "")

def generate(index, spec):
    name, sky, horizon, far, mid, near, biome = spec
    rng = random.Random(721 + index * 337)
    out = [f'''<svg xmlns="http://www.w3.org/2000/svg" width="2300" height="720" viewBox="0 0 2300 720">
<defs>
 <linearGradient id="sky" x2="0" y2="1"><stop stop-color="{sky}"/><stop offset="1" stop-color="{horizon}"/></linearGradient>
 <linearGradient id="mist" x2="0" y2="1"><stop stop-color="{horizon}" stop-opacity=".02"/><stop offset="1" stop-color="{horizon}" stop-opacity=".23"/></linearGradient>
 <linearGradient id="rock" x2="0" y2="1"><stop stop-color="{mid}"/><stop offset="1" stop-color="{near}"/></linearGradient>
</defs>
<!-- {name}: original layered, road-free illustrated panorama -->
<rect width="2300" height="720" fill="url(#sky)"/>''']
    if biome in ("night", "summit", "volcano", "arctic"):
        for i in range(125):
            x, y = rng.uniform(0,2300), rng.uniform(20,400)
            r, a = rng.uniform(.7,2.0), rng.uniform(.22,.8)
            out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="#eef5ff" opacity="{a:.2f}"/>')
    if biome in ("desert", "coast", "volcano"):
        cx,cy = (1840,145) if biome != "volcano" else (1900,180)
        out.append(f'<circle cx="{cx}" cy="{cy}" r="92" fill="{horizon}" opacity=".12"/><circle cx="{cx}" cy="{cy}" r="54" fill="{horizon}" opacity=".85"/>')
    elif biome == "night":
        out.append('<circle cx="1880" cy="150" r="54" fill="#d8e7ed" opacity=".72"/><circle cx="1900" cy="132" r="52" fill="#18233b"/>')
    elif biome in ("summit", "arctic"):
        out.append('<circle cx="1830" cy="155" r="56" fill="#d9e9ef" opacity=".72"/>')
    # wispy cloud decks on day levels, storm streamers on cold maps
    if biome in ("desert","ruins","factory","alpine","coast","jungle"):
        for cloud in range(17):
            x = cloud*151 + rng.uniform(-25,25); y = rng.uniform(90,270)
            width = rng.uniform(70,145)
            out.append(f'<path d="M{x:.0f},{y:.0f} q{width*.18:.0f},-22 {width*.35:.0f},-3 q{width*.2:.0f},-32 {width*.37:.0f},3 q{width*.3:.0f},-3 {width*.28:.0f},21 q-{width*.45:.0f},20 -{width:.0f},-1Z" fill="#f5e5c4" opacity=".14"/>')
    elif biome in ("arctic","alpine"):
        for cloud in range(12):
            x=cloud*195+rng.uniform(-30,30); y=rng.uniform(65,210)
            out.append(f'<path d="M{x:.0f},{y:.0f} q90,-35 180,0 q-50,30 -180,0Z" fill="#eaf3f4" opacity=".15"/>')
    # Far mountain skyline
    pts=[(-80,550)]
    x=-80
    while x<2390:
        x+=rng.uniform(85,175)
        top=rng.uniform(290,450)
        if biome in ("summit","alpine","arctic"): top-=rng.uniform(10,75)
        pts.extend([(x-rng.uniform(20,55),top+rng.uniform(20,70)),(x,top),(x+rng.uniform(25,70),top+rng.uniform(25,80))])
    pts.extend([(2380,570),(-80,570)])
    out.append(f'<path d="{path(pts,True)}" fill="{far}"/>')
    # Far snow caps / fractured cliff face marks
    if biome in ("summit","alpine","arctic"):
        for i in range(16):
            x=rng.uniform(0,2300); y=rng.uniform(300,435)
            out.append(f'<path d="M{x:.0f},{y:.0f} l{rng.uniform(15,42):.0f},{rng.uniform(8,18):.0f} l-18,0Z" fill="#e6eff0" opacity=".42"/>')
    # Mid-ground ridge with a natural uneven profile
    pts=[(-80,650)]
    x=-80
    while x<2390:
        x+=rng.uniform(115,220)
        y=rng.uniform(420,555)
        pts.extend([(x-rng.uniform(30,75),y+rng.uniform(-10,45)),(x,y),(x+rng.uniform(35,85),y+rng.uniform(5,50))])
    pts.extend([(2380,680),(-80,680)])
    out.append(f'<path d="{path(pts,True)}" fill="{mid}"/>')
    # biome-specific landmark silhouettes and vegetation bands
    if biome in ("desert","summit","alpine","arctic"):
        if biome == "desert":
            for i in range(10):
                x=i*255-30; w=rng.uniform(120,205); h=rng.uniform(90,180); y=rng.uniform(390,465)
                out.append(f'<path d="M{x:.0f},{y+h:.0f} L{x+14:.0f},{y+28:.0f} Q{x+w*.48:.0f},{y-15:.0f} {x+w:.0f},{y+25:.0f} L{x+w+8:.0f},{y+h:.0f}Z" fill="{near}" opacity=".76"/>')
        else:
            # Signature broken summit ridge behind climbable foreground route
            peak_y=225 if biome=="summit" else (250 if biome=="alpine" else 230)
            peak=[(0,650),(240,520),(430,420),(700,350),(940,peak_y+95),(1070,peak_y+120),(1210,peak_y),(1320,peak_y+90),(1500,peak_y+35),(1680,410),(1930,485),(2300,620),(2300,720),(0,720)]
            out.append(f'<path d="{path(peak,True)}" fill="{near}" opacity=".9"/>')
            if biome in ("alpine","arctic"):
                out.append(f'<path d="M930,{peak_y+105} L1210,{peak_y} L1320,{peak_y+90} L1265,{peak_y+57} L1210,{peak_y+77} L1162,{peak_y+41} L1090,{peak_y+101}Z" fill="#edf5f2" opacity=".86"/>')
                out.append(f'<path d="M1240,{peak_y+8} L1320,{peak_y+90} L1265,{peak_y+57}Z" fill="#d4e4e8" opacity=".8"/>')
            # strata and ledges
            for j in range(18):
                x=rng.uniform(100,2200); y=rng.uniform(475,615); w=rng.uniform(20,100)
                out.append(f'<path d="M{x:.0f},{y:.0f} l{w:.0f},-8" stroke="#c5b39a" stroke-opacity=".18" stroke-width="3"/>')
    elif biome == "ruins":
        for i in range(18):
            x=i*138+rng.uniform(-20,20); base=rng.uniform(540,615); w=rng.uniform(45,105); h=rng.uniform(45,185)
            out.append(f'<path d="M{x:.0f},{base:.0f} v-{h:.0f} h{w:.0f} v{h*.58:.0f} l-{w*.18:.0f},-{h*.1:.0f} v{h*.52:.0f}Z" fill="{near}" opacity=".86"/>')
            for win in range(3):
                wx=x+10+win*23
                if wx<x+w-5: out.append(f'<rect x="{wx:.0f}" y="{base-h*.65:.0f}" width="7" height="18" fill="#d99a67" opacity=".28"/>')
    elif biome == "factory":
        for i in range(9):
            x=i*285+60; h=rng.uniform(70,185); w=rng.uniform(115,185); base=600
            out.append(f'<path d="M{x},{base} v-{h:.0f} h{w:.0f} v{h:.0f}Z" fill="{near}"/>')
            out.append(f'<path d="M{x+w*.12:.0f},{base-h:.0f} v-85 h{w*.16:.0f} v85" fill="{near}"/>')
            out.append(f'<rect x="{x+w*.23:.0f}" y="{base-h*.72:.0f}" width="{w*.48:.0f}" height="13" fill="#e9a35c" opacity=".38"/>')
    elif biome == "night":
        for i in range(26):
            x=i*93+rng.uniform(-20,20); base=604; h=rng.uniform(40,145); w=rng.uniform(35,75)
            out.append(f'<path d="M{x:.0f},{base} v-{h:.0f} h{w:.0f} v{h:.0f}Z" fill="{near}"/>')
            for win in range(3):
                out.append(f'<rect x="{x+8+win*17:.0f}" y="{base-h*.72:.0f}" width="6" height="9" fill="#8ddbed" opacity=".48"/>')
    elif biome == "jungle":
        for i in range(32):
            x=i*75+rng.uniform(-25,25); base=650; h=rng.uniform(95,260); r=rng.uniform(28,58)
            out.append(f'<path d="M{x:.0f},{base} Q{x-10:.0f},{base-h*.55:.0f} {x:.0f},{base-h:.0f} Q{x+10:.0f},{base-h*.55:.0f} {x:.0f},{base}Z" fill="{near}"/>')
            out.append(f'<ellipse cx="{x:.0f}" cy="{base-h:.0f}" rx="{r:.0f}" ry="{r*.42:.0f}" fill="{far}"/>')
    elif biome == "coast":
        out.append('<path d="M0 495 Q350 475 640 510 T1260 498 T2300 505 V605 H0Z" fill="#428895" opacity=".72"/>')
        for i in range(30):
            x=i*85; y=510+(i%5)*17
            out.append(f'<path d="M{x} {y} q20 -7 42 0" stroke="#c5e1d8" stroke-width="3" opacity=".22" fill="none"/>')
        for i in range(9):
            x=i*285+40; y=505-rng.uniform(45,95); w=rng.uniform(110,210); h=rng.uniform(60,130)
            out.append(f'<path d="M{x:.0f},650 L{x+15:.0f},{y+h:.0f} L{x+w*.38:.0f},{y:.0f} L{x+w:.0f},{y+h*.55:.0f} L{x+w+25:.0f},650Z" fill="{near}"/>')
    elif biome == "volcano":
        out.append('<path d="M290 620 L720 333 L875 368 L1110 242 L1255 295 L1610 590Z" fill="#3b303b"/>')
        out.append('<path d="M1020 296 L1110 242 L1255 295 L1215 314 L1122 287 L1065 322Z" fill="#f28a4c" opacity=".8"/>')
        for i in range(25):
            x=rng.uniform(0,2300); y=rng.uniform(480,660)
            out.append(f'<path d="M{x:.0f},{y:.0f} l{rng.uniform(20,65):.0f},-5" stroke="#e05c3d" stroke-opacity=".26" stroke-width="4"/>')
    # soft horizon haze and grounded vegetation/rock silhouettes
    out.append('<rect y="430" width="2300" height="210" fill="url(#mist)"/>')
    for i in range(48):
        x=i*49+rng.uniform(-18,18); y=rng.uniform(600,685); radius=rng.uniform(8,27)
        col=near if i%3 else mid
        if biome in ("alpine","arctic"): col="#c8d8dc" if i%2 else "#91a7ad"
        if biome=="volcano": col="#543840" if i%2 else "#a15842"
        out.append(f'<path d="M{x-radius:.0f},{y:.0f} l{radius*.35:.0f},{-radius*.75:.0f} l{radius*.7:.0f},{-radius*.25:.0f} l{radius:.0f},{radius*.5:.0f}Z" fill="{col}" opacity=".35"/>')
    out.append('</svg>')
    (ROOT/f'level_{index+1:02d}.svg').write_text('\n'.join(out))

for i, spec in enumerate(LEVELS): generate(i, spec)
print(f'Generated {len(LEVELS)} original mission backgrounds in {ROOT}')
