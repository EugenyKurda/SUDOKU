# Contrast of the ink pairs in both themes, read from design-system/tokens.json.
# python3 tools/contrast.py
import json, pathlib, re

HERE = pathlib.Path(__file__).resolve().parent
TOKENS = json.load(open(HERE.parent / 'design-system' / 'tokens.json', encoding='utf-8'))
THEMES = [th['id'] for th in TOKENS['color']['themes']]
RAW = {tok['name']: tok['value'] for tok in TOKENS['color']['tokens']}


def color(name, theme):
    v = RAW[name]
    if isinstance(v, dict):
        v = v.get(theme, v.get(THEMES[0]))
    m = re.fullmatch(r'\{(.+)\}', v)
    return color(m.group(1), theme) if m else v


def luminance(hex_):
    h = hex_.lstrip('#')
    r, g, b = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    f = lambda c: c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)


def ratio(a, b):
    la, lb = luminance(a), luminance(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


# text 4.5:1 on every ground; lines `sen` 3:1 on the grounds they are drawn on (kami, kami-ban, kasumi)
PAIRS = [
    ('sumi', ['kami', 'kami-ban', 'kasumi', 'kage'], 4.5),
    ('enpitsu', ['kami', 'kami-ban', 'kasumi', 'kage'], 4.5),
    ('usuzumi', ['kami', 'kami-ban', 'kasumi', 'kage'], 4.5),
    ('on-sumi', ['sumi'], 4.5),
    ('sen', ['kami', 'kami-ban', 'kasumi'], 3.0),
]
low = 0
for th in THEMES:
    print('==', th)
    for fg, bgs, need in PAIRS:
        for bg in bgs:
            v = ratio(color(fg, th), color(bg, th))
            ok = v >= need
            low += not ok
            print(f'  {fg:8} on {bg:9} {v:5.2f}  {"OK" if ok else "LOW (needs %.1f)" % need}')
print('all pairs pass' if not low else f'{low} pair(s) below the target')
