"""Assemble review evidence without inventing missing measurements."""
import json,sys
from datetime import datetime,timezone
from pathlib import Path
root=Path(sys.argv[1] if len(sys.argv)>1 else 'qa/visual-parity')
def read(name):
    p=root/name
    return json.loads(p.read_text()) if p.exists() else None
report={
 'generatedAt':datetime.now(timezone.utc).isoformat(),
 'phase':2,'status':'public-native-update-tested; full-parity-not-certified',
 'references':{'frontend':'1cd7601729a81941ea50bc3448c2dc7a09b9656b','backend':'3914ba2503a7fba6ca9f232980f448e5dbd63e3a','defaultBranch':'main','website':'https://eunora-frontend.edococo4.workers.dev/','browserCheckedAtUTC':'2026-12-31T00:36:49.222Z','previousBrowserCheckUTC':'2026-12-28T08:57:36Z–08:58:13Z','publishedJS':'index-CkGugulA.js','publishedCSS':'index-D0iJANtE.css','publishedSourceDifference':'No changed bundle observed in public scope; authenticated scope unavailable. Web page-anchor residual offsets recorded separately.'},
 'baseline':{'commit':'65d74785456c8df3845f799bd638eb57231f563f','bundle':'app.eunora.Phase2Baseline','instrumentation':'Identical optional network diagnostic counters only; no baseline UI change.'},
 'executionMismatch':{'cause':'Xcode was running a different project and bundle, matching the six-tab user recording.','recordedProject':'/Users/kii/Documents/Eunora_ios/Eunora_ios.xcodeproj','recordedBundle':'devplaceholder.N1JM2UN4.Eunora-ios','updatedProject':'/Users/kii/Desktop/Eunora/Eunora.xcodeproj','updatedBundle':'pudding.inoue.Eunora','root':'EunoraApp → ContentView / NativeWebVoyage','data':'Original Item schema retained. Neither app was uninstalled or reset. Cross-bundle migration is not implemented.'},
 'viewports':[{'width':w,'height':h} for w,h in [(375,667),(375,812),(390,844),(393,852),(402,874),(430,932),(440,956)]],
 'images':{'counts':{folder:len(list((root/folder).glob('*.png'))) for folder in ['web','ios-before','ios-after','diff','motion']},'comparisons':'comparisons.json','gallery':'index.html','raw':'Original embedded color profiles retained. Gallery/difference use sRGB, 1 pixel/point.','acceptance':'Capture success is not a 2pt, 50ms, 60fps or complete pixel-parity certification.'},
 'tokens':{'colors':{'steel':'#9AB3CA','sky':'#C6DDED','sand':'#E0D8D0','foam':'#DFEAEB','navy':'#2C4A5C','muted':'#6A8A98','deep':'#5A7A92','gold':'#C49A42','paper':['#F8F0E4','#EDDEC8'],'ink':'#3A2A1A'},'fonts':'Playfair Display 1.203 / Quicksand 3.006; font-audit.json','layoutEvidence':['web/computed-styles.json','web/public-state-computed-styles.json','ios-after/text-rects.json'],'hero375':'327pt text width; heading y158 height92; body y274 height189; CoreText line boxes tested against WebKit'},
 'motion':{'sourceMilliseconds':{'introGrow':1700,'introReveal':1700,'cork':650,'shake':500,'letterOpen':1420,'unfurl':900,'textStart':1080,'textFade':800,'gumballHandle':1200,'gumballDropStart':1300,'gumballDrop':750},'scrollEvidence':['motion/native-scroll-progress.json','motion/web-scroll-progress.json'],'scrollCoverage':'7 sizes × 0/25/50/75/100% forward + 75/50/25/0% reverse; each side 63 captures. Infinite animation clocks normalized to zero in this test. Native sample isolates production Hero/Destination without the global header.','timingAcceptance':'Pure function boundaries and source durations tested; no end-to-end 50ms tolerance certification.','videos':[str(p.relative_to(root)) for p in sorted((root/'motion').glob('*.mp4'))]},
 'tests':{'finalResultBundle':'/private/tmp/eunora-phase2-delivery.xcresult','matrixResultBundle':'/private/tmp/eunora-phase2-complete.xcresult','configuration':'Release Simulator ENABLE_TESTABILITY=YES -D PARITY_CAPTURE, serial','regular':21,'finalEvidenceTests':3,'total':24,'failures':0,'matrixTests':25,'matrixFailures':0,'original13':'All retained and passed. Six Swift Testing, one responsive snapshot, five UI tests, one launch test.','newRegression':'4 unit tests + 4 UI tests; normal-root launch, age boundary, CoreText line boxes, motion boundaries, build marker, public forms, Safe Area, crew slider state.','captureOnlyWKWebView':True},
 'performance':{'environment':'iPhone 17 Simulator, iOS27.0, Xcode27.3; Release with testability; no real device.','method':'Three repetitions: menu → Letters → shelf → search Maya → open → wait 2s → close → Home. Includes XCTest automation and waits, not tap response. Launch metric has five samples. First-interactive AX has three samples and includes automation.','beforeInitial':read('before-performance.json'),'beforeRepeat':read('before-performance-repeat.json'),'afterInitial':read('after-performance-initial.json'),'afterFinal':read('after-performance-final.json'),'firstInteractiveBefore':read('before-first-interactive.json'),'firstInteractiveAfter':read('after-first-interactive.json'),'unmeasured':['real-device cold start','isolated tab or screen transition latency','tap response latency','scroll FPS','animation FPS','CPU percentage'],'hitches':'XCTHitchMetric produced no samples; absence is not zero hitches.','interpretation':'Both baseline runs retained. Host/runtime variance is material; no unconditional improvement or 60fps claim.'},
 'api':{'before':read('before-api.json'),'after':read('after-api.json'),'newPublicReads':['bonus_challenges','announcements'],'security':'No tokens, query strings or bodies in counters. No database/backend deployment. Authentication guards and existing profile paths preserved.'},
 'knownDifferences':['Native 44pt interaction targets, Safe Area, selectable text and OS form pickers are intentional iOS adaptations.','Web reference has a global fixed header while isolated component captures do not. Web anchor positions can leave residual 20–40px offsets.','Random stars, fish/waves, public messages/counts and random quests can differ between captures.','Some Lighthouse panel spacing/backdrop blur, footer blur, heading letter-spacing reveal and CJK fallback are not certified identical.','Crew public preview omits the source regional contact-number sentence and retains a Lighthouse route.','Small-screen letter body is height-capped for Safe Area; long text / largest Dynamic Type is not exhaustively verified.'],
 'unverified':['Authenticated screens: no test account supplied.','Signup/reset public forms implemented; production account creation and recovery writes remain unavailable/unverified.','Private notebook, posts, hearts, profile/account updates and persistence across real authenticated sessions are not certified.','Old six-tab app data resides in another bundle; cross-bundle migration is not implemented.','Release real-device Instruments, 60fps and all Dynamic Type sizes remain unmeasured.'],
 'documentation':['../../docs/WEB_SYNC.md','../../docs/QA_RESULTS.md']
}
report['performance'].update({
 'beforeSameDay':read('before-performance-dec31.json'),
 'afterSameDayRepeat':read('after-performance-repeat-dec31.json'),
 'afterCacheFix':read('after-performance-cache-fix.json'),
 'firstInteractiveBeforeSameDay':read('before-first-interactive-dec31.json'),
 'excludedRun':{'file':'after-performance-concurrent-builds.json','reason':'Concurrent Debug/Release builds overlapped this run. Retained as raw evidence; excluded from before/after comparison.'},
 'sameDayOrder':'Final after run → baseline rerun → final after repeat. Simulator remains warm; no reboot or data reset between these measurements.',
 'hitches':'XCTHitchMetric returned no samples. xctrace Animation Hitches explicitly reported that Hitches is unsupported on iOS Simulator. FPS and hitch counts remain unmeasured.',
 'instrumentsAttempt':'/private/tmp/eunora-phase2-animation-hitches.trace',
})
report['api']['beforeSameDay']=read('before-api-dec31.json')
report['tokens']['heroGeometryEvidence']='hero-geometry.json'
report['tokens']['backdropBlur']={'letter':12,'shelfAndInformation':6,'implementation':'Blur the paused native background, rather than introducing a system material tint.'}
report['motion']['videos']=['motion/compare-intro.mp4','motion/compare-letters.mp4','motion/compare-gumball.mp4']
report['motion']['editingManifest']='motion/comparison-edits.json'
report['motion']['recordingMetadata']='motion/ios-public-motion-aligned.recording.json'
report['motion']['rawNotes']='Earlier ios-public-motion.mp4 is superseded for Intro and backdrop blur. Final Intro uses ios-intro-final.mp4; final Letters/Gumball use ios-public-motion-aligned.mp4. Web recording is from Dec28, same published bundle; native final recording is Dec31. Quests, suggested names, decor phase and random bonus text can differ.'
report['motion']['introFix']='Explicit TimelineView samples prevent delayed implicit wordmark animations losing initial values during first layout. Four SVG segments use 4pt stroke after 2× viewBox scaling. Source durations preserved.'
report['tests']['additionalReviewResultBundle']='/private/tmp/eunora-phase2-aligned-review.xcresult'
report['tests']['additionalReviewTests']=2
report['tests']['matrixScope']='27 public component states at seven logical sizes, first viewport. Does not cover every scroll position, focus/keyboard/error/locale/Dynamic Type state. Header/Safe Area integration is checked separately by UI tests and actual normal launch.'
report['normalInstallation']=read('main-install-check.json')
report['builds']={name:{'log':path,'succeeded':'** BUILD SUCCEEDED **' in Path(path).read_text()} for name,path in {
 'debugSimulator':'/private/tmp/eunora-phase2-debug-complete.log',
 'releaseSimulatorShipping':'/private/tmp/eunora-phase2-shipping-complete.log',
 'releaseIPhoneUnsigned':'/private/tmp/eunora-phase2-device-complete.log',
}.items()}
import hashlib,subprocess
digest=hashlib.sha256()
for path in sorted(Path('Eunora').glob('*.swift')):
 digest.update(str(path).encode());digest.update(path.read_bytes())
report['workingTree']={'baseCommit':subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),'appSwiftFingerprintSHA256':digest.hexdigest(),'phase2Uncommitted':bool(subprocess.check_output(['git','status','--porcelain','--','Eunora','Eunora.xcodeproj'],text=True).strip()),'note':'Code snapshot at report generation; publication status is verified separately against the remote branch.'}
report['knownDifferences']+=['Decor behind blocking modals is paused to avoid unnecessary work. This differs from the live Web background.','Individual card/footer backdrop blur, heading letter-spacing reveal and complete long-section scroll coverage are not fully reproduced or certified.']
report['artifactStorage']={'versioned': 'Application code, reports, 1x JPEG previews, diff PNGs, compact comparison and CFR videos.', 'localOnly': 'Full-resolution web/ios-before/ios-after PNG captures (except normal launch evidence), motion PNG captures and raw MP4 recordings.', 'preservation': 'Local files retained; original unpushed commit preserved at backup/eunora-push-before-cleanup-997dfd5.'}
(root/'report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print('Wrote report.json with explicit unavailable measurements')
