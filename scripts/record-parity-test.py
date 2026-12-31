"""Record one native XCTest flow with simctl; never resets or erases a device."""
import argparse,json,signal,subprocess,threading,time
from datetime import datetime,timezone
from pathlib import Path

p=argparse.ArgumentParser()
p.add_argument('--log',required=True);p.add_argument('--device',required=True)
p.add_argument('--output',required=True);p.add_argument('--test',default='testRecordNativePublicMotion')
a=p.parse_args();log=Path(a.log);output=Path(a.output)
deadline=time.monotonic()+900
def now():return datetime.now(timezone.utc).isoformat()
while time.monotonic()<deadline:
    lines=log.read_text(errors='replace').splitlines() if log.exists() else []
    if any(a.test+"]' started." in line for line in lines):break
    time.sleep(0.5)
else:raise SystemExit('Target test did not start within 15 minutes')
output.parent.mkdir(parents=True,exist_ok=True)
events={'test':a.test,'requestedAtUTC':now(),'device':a.device,'output':output.name,'notes':'Recording readiness and XCTest wall times are approximate alignment evidence, not frame timing or FPS measurements.'}
with output.with_suffix('.recording.log').open('w') as stream:
    proc=subprocess.Popen(['xcrun','simctl','io',a.device,'recordVideo','--codec=h264',str(output)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
    def drain():
        for line in proc.stdout:
            stream.write(line);stream.flush()
            if 'Recording started' in line:events['readyAtUTC']=now()
    thread=threading.Thread(target=drain,daemon=True);thread.start()
    try:
        while time.monotonic()<deadline:
            lines=log.read_text(errors='replace').splitlines()
            end=[line for line in lines if a.test+"]' passed" in line or a.test+"]' failed" in line]
            if end:
                events['testEndAtUTC']=now();events['testResult']=end[-1];break
            if proc.poll() is not None:raise RuntimeError('Recorder exited before test completed')
            time.sleep(0.5)
    finally:
        if proc.poll() is None:proc.send_signal(signal.SIGINT)
        proc.wait(timeout=30);thread.join(timeout=5)
        events['finishedAtUTC']=now()
        output.with_suffix('.recording.json').write_text(json.dumps(events,indent=2)+'\n')
print(f'Recorded {a.test}: {output}')
