"""Create silent, side-by-side review clips from actual recorded operations."""
import argparse,json,re,subprocess,statistics
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

p=argparse.ArgumentParser();p.add_argument('--ffmpeg',required=True);p.add_argument('--log',required=True)
p.add_argument('--native',required=True)
p.add_argument('--review-native');p.add_argument('--review-web')
p.add_argument('--native-bottle',type=float);p.add_argument('--native-handle',type=float);p.add_argument('--native-open',type=float)
a=p.parse_args()
original=Path(a.native);root=original.parent
native=Path(a.review_native) if a.review_native else original
web=Path(a.review_web) if a.review_web else root/'web-public-motion.mp4'
record=json.loads(original.with_suffix('.recording.json').read_text())
lines=Path(a.log).read_text().splitlines()
start=next(i for i,line in enumerate(lines) if "testRecordNativePublicMotion]' started." in line)
end=next(i for i in range(start+1,len(lines)) if "testRecordNativePublicMotion]' passed" in lines[i])
flow=lines[start:end]
date=next(re.search(r'Start Test at ([\d :.-]+)',line)[1].strip().rstrip('.') for line in flow if 'Start Test at ' in line)
test_start=datetime.fromisoformat(date).replace(tzinfo=ZoneInfo('Asia/Tokyo'))
ready=datetime.fromisoformat(record['readyAtUTC'])
offset=(test_start-ready).total_seconds()
def event(label):
    index=next(i for i,line in enumerate(flow) if ' Tap "' in line and label in line)
    line=next(line for line in flow[index:] if 'Synthesize event' in line)
    return max(0,offset+float(re.search(r't =\s*([\d.]+)s',line)[1])+0.05)

events={'bottle':event('Read letter from'),'handle':event('Turn the handle'),'gumballOpen':event('Tap your gumball to open it!')}
edits=json.loads((root/'comparison-edits.json').read_text())
edits['xctestWallClockEstimatesNotUsed']=events
if all(value is not None for value in [a.native_bottle,a.native_handle,a.native_open]):
    events={'bottle':a.native_bottle,'handle':a.native_handle,'gumballOpen':a.native_open}
    edits['nativeObservedMediaEventsSeconds']=events
    edits['nativeEventBasis']='Reviewed CFR media frames. XCTest wall time is not treated as the recording presentation clock.'
edits['notes']=['Web left / iOS right. Review encoding is 30fps, not measured app FPS.','Source presentation timestamps are resampled to CFR before selecting intervals; no playback speed changes.','Native media event positions are reviewed independently of XCTest wall time. No input latency or 50ms parity certification.','Public data, suggested names, decor phase, scroll stopping position and Safe Area headers can differ.','Gumball concatenates separately aligned spin/drop and opening segments; the gap between taps is removed explicitly.']
def backdrop_onset(path,expected):
    start=max(0,expected+0.6)
    # A narrow strip outside the paper and bottles detects the displayed dimming.
    # Capture clocks differ from XCTest wall time; never infer tap latency here.
    values=subprocess.check_output([a.ffmpeg,'-hide_banner','-loglevel','error','-i',str(path),'-vf',f'fps=30,trim=start={start}:duration=4,setpts=PTS-STARTPTS,scale=402:874,crop=4:170:2:100,scale=1:1:flags=area,format=gray','-f','rawvideo','pipe:1'])
    baseline=statistics.median(values[:10])
    index=next((i for i in range(10,len(values)-2) if all(v<baseline-15 for v in values[i:i+3])),None)
    if index is None:raise RuntimeError('Cannot identify modal backdrop onset; review recording manually')
    return {'startSeconds':start,'onsetSeconds':start+index/30,'sampleRate':30,'stripGrayValues':list(values),'initialMedian':baseline}
web_onset=backdrop_onset(web,25.7);native_onset=backdrop_onset(native,events['bottle'])
correction=native_onset['onsetSeconds']-1.42-events['bottle']
edits['displayedBackdropAlignment']={'web':web_onset,'native':native_onset,'nativeObservedEventAdjustmentSeconds':correction,'method':'Synchronize displayed backdrop onset. Cork pre-roll uses the 1420ms source timer. This does not measure tap response or certify 50ms timing parity.'}
edits['notes']+=['Letter media positions are adjusted to displayed backdrop onset. No playback speed changes are applied.']
events={key:value+correction for key,value in events.items()}
def compose(name,w,n,duration):
    dest=root/f'compare-{name}.mp4'
    command=[a.ffmpeg,'-y','-hide_banner','-loglevel','error','-i',str(web),'-i',str(native),'-filter_complex',f'[0:v]fps=30,trim=start={w}:duration={duration},setpts=PTS-STARTPTS,scale=402:874[w];[1:v]fps=30,trim=start={n}:duration={duration},setpts=PTS-STARTPTS,scale=402:874[n];[w][n]hstack=inputs=2[v]','-map','[v]','-t',str(duration),'-c:v','libx264','-preset','fast','-crf','22','-pix_fmt','yuv420p','-movflags','+faststart','-an',str(dest)]
    subprocess.run(command,check=True)
    edits['segments'][name]={'web':{'file':web.name,'startSeconds':w},'native':{'file':native.name,'startSeconds':n},'durationSeconds':duration}

compose('letters',web_onset['onsetSeconds']-1.42-0.45,max(0,events['bottle']-0.45),5.2)
compose('gumball-spin',37.6,max(0,events['handle']-0.3),2.5)
compose('gumball-open',40.0,max(0,events['gumballOpen']-0.25),2)
subprocess.run([a.ffmpeg,'-y','-hide_banner','-loglevel','error','-i',str(root/'compare-gumball-spin.mp4'),'-i',str(root/'compare-gumball-open.mp4'),'-filter_complex','[0:v][1:v]concat=n=2:v=1:a=0[v]','-map','[v]','-c:v','libx264','-preset','fast','-crf','22','-pix_fmt','yuv420p','-movflags','+faststart','-an',str(root/'compare-gumball.mp4')],check=True)
(root/'comparison-edits.json').write_text(json.dumps(edits,indent=2)+'\n')
print('Created Letters and Gumball comparisons; left=Web, right=iOS')
