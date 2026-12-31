#!/usr/bin/env python3
"""Normalize XCTest attachment names without changing image data."""
import json,re,shutil,sys
from pathlib import Path
root=Path(sys.argv[1]);out=Path(sys.argv[2])
count=0
for test in json.loads((root/'manifest.json').read_text()):
 for a in test['attachments']:
  name=a['suggestedHumanReadableName']
  m=re.match(r'(ios-before|ios-after|web|motion)__(.+?__\d+x\d+)(?:_\d+_.*)?\.png$',name)
  if m:
   folder=out/m[1];folder.mkdir(parents=True,exist_ok=True)
   shutil.copy2(root/a['exportedFileName'],folder/(m[2]+'.png'));count+=1
  elif name.startswith('web-mobile-computed-styles'):
   (out/'web').mkdir(parents=True,exist_ok=True)
   shutil.copy2(root/a['exportedFileName'],out/'web'/'computed-styles.json')
print(f'Exported {count} images')

# Preserve public style / geometry / timing data as structured evidence.
for test in json.loads((root/'manifest.json').read_text()):
 for a in test['attachments']:
  name=a['suggestedHumanReadableName']
  src=root/a['exportedFileName']
  targets={
   'web-public-state-computed-styles':'web/public-state-computed-styles.json',
   'native-scroll-progress-measurements':'motion/native-scroll-progress.json',
   'web-scroll-progress-measurements':'motion/web-scroll-progress.json',
   'web-motion-events':'motion/web-motion-events.json',
  }
  for prefix,target in targets.items():
   if name.startswith(prefix):
    dest=out/target;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dest)
  if name.startswith('ios-after-text-rects'):
   dest=out/'ios-after'/'text-rects.json';dest.parent.mkdir(parents=True,exist_ok=True)
   new=json.loads(src.read_text());old=json.loads(dest.read_text()) if dest.exists() else []
   def key(row):return (row['screen'],row['viewport']['width'],row['viewport']['height'])
   changed={key(row) for row in new}
   merged=[row for row in old if key(row) not in changed]+new
   dest.write_text(json.dumps(merged,ensure_ascii=False,indent=2)+'\n')
