# Builds local preview pages: tokens.css (laid out like the design-system page's compiled one)
# and one page per component preview, with React from jsDelivr.
# python3 tools/local_preview.py design-system <out-dir> [light|dark]
# then serve <out-dir> (python3 -m http.server) and open e.g. Prototype.html
import json, re, sys, pathlib
DS = pathlib.Path(sys.argv[1]); OUT = pathlib.Path(sys.argv[2]); OUT.mkdir(parents=True, exist_ok=True)
t = json.load(open(DS/'tokens.json'))
themes = [th['id'] for th in t['color']['themes']]
first = themes[0]
def val(v, th):
    if isinstance(v, str): return v if th == first else None
    return v.get(th)
def css_val(v):
    m = re.fullmatch(r'\{(.+)\}', v)
    return f'var(--{m.group(1)})' if m else v
blocks = {th: [] for th in themes}
for fam in ('color', 'shadow'):
    for tok in t.get(fam, {}).get('tokens', []):
        for th in themes:
            v = val(tok['value'], th)
            if v is None and th != first:
                # aliases are re-declared per theme
                v0 = val(tok['value'], first)
                if v0 and v0.startswith('{'): v = v0
            if v: blocks[th].append(f'  --{tok["name"]}: {css_val(v)};')
out = [f':root, [data-theme="{first}"] {{'] + blocks[first] + ['}']
for th in themes[1:]:
    out += [f'[data-theme="{th}"] {{'] + blocks[th] + ['}']
root = []
for fam, body in t.items():
    if fam in ('color', 'shadow', 'type', 'name', 'version'): continue
    if isinstance(body, dict) and 'tokens' in body:
        for tok in body['tokens']: root.append(f'  --{tok["name"]}: {tok["value"]};')
for k, v in t['type']['families'].items(): root.append(f'  --font-{k}: {v};')
out += [':root {'] + root + ['}']
for g in t['type']['groups']:
    for s in g['styles']:
        fam = s.get('family', g['family'])
        props = [f'font-family: var(--font-{fam})', f'font-size: {s["fontSize"]}']
        if 'lineHeight' in s: props.append(f'line-height: {s["lineHeight"]}')
        if 'fontWeight' in s: props.append(f'font-weight: {s["fontWeight"]}')
        if 'letterSpacing' in s: props.append(f'letter-spacing: {s["letterSpacing"]}')
        out.append(f'.{s["name"]} {{ ' + '; '.join(props) + '; }')
(OUT/'tokens.css').write_text('\n'.join(out) + '\n')
# test pages
head_inject = ('<link rel="stylesheet" href="tokens.css">\n<link rel="stylesheet" href="bundle.css">\n'
  '<script src="https://cdn.jsdelivr.net/npm/react@18.3.1/umd/react.production.min.js"></script>\n'
  '<script src="https://cdn.jsdelivr.net/npm/react-dom@18.3.1/umd/react-dom.production.min.js"></script>\n'
  '<script src="bundle.js"></script>\n')
(OUT/'bundle.css').write_text((DS/'components/bundle.css').read_text())
(OUT/'bundle.js').write_text((DS/'components/bundle.js').read_text())
theme = sys.argv[3] if len(sys.argv) > 3 else 'light'
for prev in sorted((DS/'components').glob('*/preview.html')):
    html = prev.read_text()
    marker = html.split('\n', 1)[0]
    html = html.replace('<html lang="ru">', f'<html lang="ru" data-theme="{theme}">').replace('<html lang="en">', f'<html lang="en" data-theme="{theme}">').replace('<html>', f'<html data-theme="{theme}">')
    html = html.replace('<head>', '<head>\n' + head_inject, 1)
    (OUT/f'{prev.parent.name}.html').write_text(html)
    print(prev.parent.name, marker)
