"""Build a local review gallery. Pixel differences are evidence, not pass/fail."""
import io,json,html,sys
from pathlib import Path
from PIL import Image,ImageCms,ImageChops,ImageStat

root=Path(sys.argv[1] if len(sys.argv)>1 else 'qa/visual-parity')
srgb=ImageCms.createProfile('sRGB')
def normalized(path,size):
    im=Image.open(path)
    if im.info.get('icc_profile'):
        im=ImageCms.profileToProfile(im,ImageCms.ImageCmsProfile(io.BytesIO(im.info['icc_profile'])),srgb,outputMode='RGB')
    else: im=im.convert('RGB')
    return im.resize(size,Image.Resampling.LANCZOS)

rows=[]
for after in sorted((root/'ios-after').glob('*__*x*.png')):
    state,viewport=after.stem.rsplit('__',1)
    width,height=map(int,viewport.split('x'));size=(width,height)
    web=root/'web'/after.name;before=root/'ios-before'/after.name
    if not web.exists():continue
    a=normalized(after,size);w=normalized(web,size)
    diff=ImageChops.difference(w,a)
    target=root/'diff'/after.name;target.parent.mkdir(parents=True,exist_ok=True)
    diff.point(lambda v:min(255,v*3)).save(target,optimize=True)
    row={'state':state,'viewport':{'width':width,'height':height},'web':str(web.relative_to(root)),'before':str(before.relative_to(root)) if before.exists() else None,'after':str(after.relative_to(root)),'diff':str(target.relative_to(root)),'meanAbsoluteRGBDifference':round(sum(ImageStat.Stat(diff).mean)/3,4),'classification':'review-required','note':'sRGB, 1 image pixel per logical point; difference amplified 3×. Header, OS controls, capture scroll offset, dynamic data, random decor and motion phase are not aligned or masked. No pixel-parity acceptance inferred.'}
    rows.append(row)
    # Compact, color-managed 1× previews; original PNGs remain unmodified.
    for label,path in [('web',web),('ios-before',before),('ios-after',after)]:
        if path.exists():
            dest=root/'review'/label/after.with_suffix('.jpg').name
            dest.parent.mkdir(parents=True,exist_ok=True)
            normalized(path,size).save(dest,quality=88)

(root/'comparisons.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n')
payload=json.dumps(rows,ensure_ascii=False).replace('</','<\\/')
page='''<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Eunora Phase 2 review</title><style>body{font:16px system-ui;background:#dfeaeb;color:#2c4a5c;margin:24px}select{font:inherit;padding:8px}section{display:flex;gap:16px;align-items:flex-start;overflow:auto}figure{margin:16px 0}img{max-width:375px;width:100%;height:auto}figcaption{margin-bottom:8px}p{max-width:1000px}code{overflow-wrap:anywhere}</style><h1>Eunora Phase 2 比較</h1><p>公開Web / 変更前 / 変更後 / 差分。原画像の色プロファイルをsRGBへ変換した論理1×プレビューです。原寸PNG・未編集録画はローカル保存で、Gitには軽量プレビュー・差分・比較動画を収録します。差分は3倍強調。固定ヘッダー、撮影時のスクロール位置、OSコントロール、動的データ、装飾の乱数・位相が異なるため、数値を合否判定に使用していません。</p><label>画面 <select id="state"></select></label> <label>サイズ <select id="size"></select></label><p id="note"></p><section id="images"></section><p><a href="report.json">report.json</a> · <a href="comparisons.json">比較一覧</a> · <a href="../..//docs/QA_RESULTS.md">検証記録</a></p><script>const data=PAYLOAD;const s=document.querySelector('#state'),z=document.querySelector('#size');for(const v of [...new Set(data.map(r=>r.state))])s.add(new Option(v,v));for(const v of [...new Set(data.map(r=>r.viewport.width+'x'+r.viewport.height))])z.add(new Option(v,v));function render(){const r=data.find(r=>r.state===s.value&&r.viewport.width+'x'+r.viewport.height===z.value);const out=document.querySelector('#images');out.replaceChildren();if(!r)return;document.querySelector('#note').textContent='未補正の画像差（平均RGB）: '+r.meanAbsoluteRGBDifference+' / 255 — 要レビュー';for(const [key,label,folder] of [['web','公開Web','web'],['before','変更前','ios-before'],['after','変更後','ios-after'],['diff','差分 ×3',null]]){const f=document.createElement('figure'),c=document.createElement('figcaption');c.textContent=label;f.append(c);if(r[key]){const a=document.createElement('a'),i=document.createElement('img');i.src=folder?'review/'+folder+'/'+r.state+'__'+z.value+'.jpg':r[key];a.href=i.src;i.alt=label+' '+r.state;a.append(i);f.append(a)}else f.append('変更前には未実装または同状態の撮影なし');out.append(f)}}s.onchange=z.onchange=render;render();</script>'''.replace('PAYLOAD',payload)
motion='''<h2>アニメーション比較</h2><p>左が公開Web、右がiOS。30fpsのレビュー用動画であり、アプリの描画FPSではありません。手紙は表示された背景暗転を基準に同期。ガムボールは回転・排出と開封を別々に合わせて連結しています。タップ応答・50ms一致の証明ではありません。</p><section>'''
for name,title in [('intro','Intro'),('letters','Letters'),('gumball','Gumball')]:
    if (root/'motion'/f'compare-{name}.mp4').exists():
        motion+=f'<figure><figcaption>{title}</figcaption><video controls playsinline muted preload="metadata" style="width:402px;max-width:100%" src="motion/compare-{name}.mp4"></video></figure>'
motion+='</section><p><a href="motion/comparison-edits.json">区間・同期方法</a> · <a href="ios-after/main-normal-root.png">iPhone 17での通常起動</a></p>'
page=page.replace('<script>',motion+'<script>',1).replace('../..//docs/','../../docs/')
(root/'index.html').write_text(page)
print(f'{len(rows)} review comparisons, original images preserved')
