# Builds design-system/components/Prototype/preview.html from proto_template.html,
# the puzzle generator (generator/sudoku.js, built in for new games) and the archive puzzles.
# Run from anywhere: python3 tools/build_proto.py
import json, os, pathlib
HERE = pathlib.Path(__file__).resolve().parent
A = json.load(open(HERE / 'puzzles.json'))['archive']
engine = open(HERE.parent / 'generator' / 'sudoku.js', encoding='utf-8').read().strip()
t = open(HERE / 'proto_template.html', encoding='utf-8').read()
assert t.count('/*ENGINE*/') == 1 and t.count('/*ARCHIVE*/') == 1
t = t.replace('/*ENGINE*/', engine)
t = t.replace('/*ARCHIVE*/', json.dumps([{'givens': a['givens'], 'solution': a['solution']} for a in A], separators=(',', ':')))
for block in t.split('<script>')[1:]:
    assert '</script' not in block.split('</script>')[0]
out = HERE.parent / 'design-system' / 'components' / 'Prototype'
os.makedirs(out, exist_ok=True)
open(out / 'preview.html', 'w', encoding='utf-8').write(t)
print('prototype', len(t.encode()))
