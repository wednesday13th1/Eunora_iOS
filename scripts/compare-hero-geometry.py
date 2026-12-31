"""Match the independently captured mobile DOM and native CoreText line boxes."""
import json
from pathlib import Path
root=Path('qa/visual-parity')
web=json.loads((root/'web/public-state-computed-styles.json').read_text())
native=json.loads((root/'ios-after/text-rects.json').read_text())
rows=[]
for state in web:
    if state['state']!='menu':continue # Hero remains at scroll=0 under the menu.
    viewport=state['viewport']
    for item in native:
        if item['screen']!='hero' or item['viewport']!=viewport:continue
        matches=[e for e in state['elements'] if e['tag'] in ('H1','P') and e['text']==item['text'][:160]]
        if len(matches)!=1:continue
        source=matches[0]
        rows.append({'viewport':viewport,'text':item['text'],'native':item['rect'],'web':source['rect'],'delta':{k:round(item['rect'][k]-source['rect'][k],4) for k in ['x','y','width','height']},'scope':'Hero line boxes only; glyph rasterization, CTA, header, decor and all other sections are excluded.'})
(root/'hero-geometry.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n')
print(f'{len(rows)} Hero heading/body matches; maximum rect delta = {max(abs(v) for r in rows for v in r["delta"].values()):.3f}pt')
