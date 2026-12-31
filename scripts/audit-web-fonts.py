"""Compare the checked-out self-hosted Web fonts against bundled native TTFs.
Requires fonttools[brotli]. Does not fetch fonts or change the app's resources.
"""
import json, sys
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

root, output = Path(sys.argv[1]), Path(sys.argv[2])
resources = Path(__file__).resolve().parent.parent / 'Eunora/Resources'
rows = []
for family, weight, style in [('PlayfairDisplay',400,'normal'),('PlayfairDisplay',600,'normal'),('PlayfairDisplay',400,'italic')]+[('Quicksand',w,'normal') for w in [300,400,500,600,700]]:
    web_name = f'playfair-display-latin-{weight}-{style}.woff2' if family == 'PlayfairDisplay' else 'quicksand-latin-wght-normal.woff2'
    web = TTFont(root/'src/fonts'/web_name)
    if 'fvar' in web:
        web = instantiateVariableFont(web, {'wght':weight}, inplace=False)
    native_name = f'{family}-{style}-{weight}.ttf'
    native = TTFont(resources/native_name)
    wc, nc = web.getBestCmap(), native.getBestCmap()
    shared = sorted(set(wc) & set(nc))
    different = [cp for cp in shared if web['hmtx'].metrics[wc[cp]] != native['hmtx'].metrics[nc[cp]]]
    rows.append({'web':web_name, 'native':native_name, 'weight':weight,
        'webVersion':web['name'].getDebugName(5),'nativeVersion':native['name'].getDebugName(5),
        'unitsPerEm':[web['head'].unitsPerEm,native['head'].unitsPerEm],
        'ascent':[web['hhea'].ascent,native['hhea'].ascent], 'descent':[web['hhea'].descent,native['hhea'].descent],
        'commonUnicodeGlyphs':len(shared),'advanceOrBearingDifferences':different,
        'scope':'Latin self-hosted subset; this does not prove CJK fallback equivalence'})
output.parent.mkdir(parents=True,exist_ok=True)
output.write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n')
for row in rows:
    print(row['native'], 'common glyphs:',row['commonUnicodeGlyphs'],'metrics differences:',len(row['advanceOrBearingDifferences']))
