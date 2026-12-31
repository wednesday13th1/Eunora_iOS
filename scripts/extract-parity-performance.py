"""Preserve raw XCTest metric samples; does not infer FPS or tap latency."""
import json,re,sys
from pathlib import Path
rows=[]
for line in Path(sys.argv[1]).read_text().splitlines():
 m=re.search(r"Test Case '.* (test\w+)\]' measured \[([^]]+)\] average: ([\d.-]+),.*?values: \[([^]]+)\].*?performanceMetricID:([^,]+)",line)
 if m:
  case,metric,average,values,identifier=m.groups()
  rows.append({'test':case,'metric':metric,'average':float(average),'values':[float(v) for v in values.split(',')],'identifier':identifier})
Path(sys.argv[2]).write_text(json.dumps(rows,indent=2)+'\n')
print(f'{len(rows)} recorded metrics; absent hitch metrics remain unmeasured')
