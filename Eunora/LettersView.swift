import SwiftUI

struct LettersView:View {
    let store:LetterStore
    let viewport:CGSize
    let onOpen:(WebLetter)->Void
    let onShelf:()->Void
    let onLogin:()->Void
    var body:some View {
        FloatingLetterGallery(letters:store.featured,viewport:viewport,onOpen:onOpen,onShelf:onShelf,onLogin:onLogin,total:store.letters.count)
            .padding(.horizontal,EunoraTheme.pageInset).padding(.bottom,110).frame(maxWidth:.infinity)
            .background(OceanLifeView())
            .background(LinearGradient(colors:[EunoraTheme.foam,EunoraTheme.sky,EunoraTheme.steel],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.bottom) { SeabedView().frame(height:90) }
            .overlay(alignment:.bottom) { OceanWaves(colors:[EunoraTheme.steel,Color(hex:0x7A9AB0),EunoraTheme.deep]).frame(height:100).allowsHitTesting(false) }
            .task { await store.load() }
    }
}
private struct ShakeFrame { var x:CGFloat=0; var angle:Double=0 }
private struct CorkFrame { var x:CGFloat=0; var y:CGFloat=0; var rotation:Double=0; var opacity:Double=1 }
struct BottleView: View {
    let letter:WebLetter
    let onOpen:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @State private var popping = false
    @State private var visible = false
    @State private var corkTrigger=0
    @State private var openTask:Task<Void,Never>?
    private var bottleAsset:String { "bottle-\((["#4e7d70","#3d6878","#4a6875","#7d6040","#3d6880","#4a5878"].firstIndex(of:letter.glassColor) ?? 0)+1)" }
    var body: some View {
        let motionReduced=reduceMotion
        return Button {
            guard !popping else { return }
            popping = true; corkTrigger += 1
            openTask = Task { @MainActor in
                do { try await Task.sleep(nanoseconds:reduceMotion ? 100_000_000 : EunoraTheme.bottleDelay) }
                catch { popping = false; return }
                guard !Task.isCancelled else { return }
                onOpen()
                popping = false
            }
        } label: {
            VStack(spacing:10) {
                TimelineView(.animation(minimumInterval:1/60,paused:reduceMotion || popping || !visible || !motionActive || scenePhase != .active)) { context in
                    let phase = reduceMotion ? 0 : sin((context.date.timeIntervalSinceReferenceDate - Double(letter.id-1)*0.3) * .pi / 2)
                    ZStack(alignment:.top) {
                        WebArtwork(name:bottleAsset,width:64,height:185).offset(y:24)
                            .keyframeAnimator(initialValue:ShakeFrame(),trigger:corkTrigger) { view,value in
                                view.offset(x:motionReduced ? 0 : value.x).rotationEffect(.degrees(motionReduced ? 0 : value.angle))
                            } keyframes: { _ in
                                KeyframeTrack(\.x) { MoveKeyframe(CGFloat(0)); LinearKeyframe(-3,duration:0.1); LinearKeyframe(3,duration:0.1); LinearKeyframe(-2,duration:0.1); LinearKeyframe(2,duration:0.1); LinearKeyframe(0,duration:0.1) }
                                KeyframeTrack(\.angle) { MoveKeyframe(0.0); LinearKeyframe(-3.5,duration:0.1); LinearKeyframe(3,duration:0.1); LinearKeyframe(-2,duration:0.1); LinearKeyframe(2,duration:0.1); LinearKeyframe(0,duration:0.1) }
                            }
                        WebArtwork(name:"bottle-cork",width:20,height:24)
                            .keyframeAnimator(initialValue:CorkFrame(),trigger:corkTrigger) { view,value in
                                view.offset(x:value.x,y:value.y-2).rotationEffect(.degrees(value.rotation)).opacity(value.opacity)
                            } keyframes: { _ in
                                KeyframeTrack(\.y) { MoveKeyframe(CGFloat(0)); LinearKeyframe(-14,duration:0.0975); LinearKeyframe(-62,duration:0.195); LinearKeyframe(-100,duration:0.195); LinearKeyframe(-148,duration:0.1625) }
                                KeyframeTrack(\.x) { MoveKeyframe(CGFloat(0)); LinearKeyframe(0,duration:0.0975); LinearKeyframe(1.3,duration:0.195); LinearKeyframe(5.1,duration:0.195); LinearKeyframe(9,duration:0.1625) }
                                KeyframeTrack(\.rotation) { MoveKeyframe(0.0); LinearKeyframe(-10,duration:0.0975); LinearKeyframe(-24,duration:0.195); LinearKeyframe(12,duration:0.195); LinearKeyframe(38,duration:0.1625) }
                                KeyframeTrack(\.opacity) { MoveKeyframe(1.0); LinearKeyframe(1,duration:0.0975); LinearKeyframe(0.9,duration:0.195); LinearKeyframe(0.4,duration:0.195); LinearKeyframe(0,duration:0.1625) }
                            }.opacity(popping && !reduceMotion ? 1 : 0)
                        if !popping { WebArtwork(name:"bottle-cork",width:20,height:24).offset(y:-2) }
                    }.frame(width:64,height:209).rotationEffect(.degrees(popping ? 0 : phase*2.5)).offset(y:popping ? 0 : phase*4.5-4.5)
                }
                Text(letter.name).font(EunoraTheme.body(13,weight:.bold))
                Text(letter.preview).font(EunoraTheme.body(11)).foregroundStyle(EunoraTheme.muted).lineSpacing(4).multilineTextAlignment(.center)
            }
        }.buttonStyle(.plain).accessibilityLabel("Read letter from \(letter.name)")
            .onAppear { visible = true }.onDisappear { visible = false; openTask?.cancel(); popping = false }
    }
}

struct LetterScrollView: View {
    let letter:WebLetter
    let onClose:()->Void
    var heartCount:Int=0
    var onHeart:()->Void={}
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var unfolded = false
    @State private var textVisible = false
    @AccessibilityFocusState private var closeFocused:Bool
    var body: some View {
        GeometryReader { geo in
            ZStack {
                EunoraTheme.navy.opacity(0.3).ignoresSafeArea().onTapGesture(perform:onClose)
                VStack(spacing:0) {
                    rod
                    VStack(alignment:.leading,spacing:18) {
                        HStack(alignment:.top,spacing:12) {
                            WebArtwork(name:"Heartletter",width:36,height:36)
                            VStack(alignment:.leading,spacing:2) {
                                Text("A letter from \(letter.name)").font(EunoraTheme.display(18))
                                Text("FOUND WASHED ASHORE").font(EunoraTheme.body(11)).tracking(0.88).foregroundStyle(Color(hex:0x9A8060))
                            }
                            Spacer(minLength:0)
                            Button("×",action:onClose).font(.system(size:17)).frame(width:44,height:44).background(EunoraTheme.ink.opacity(0.08),in:Circle()).accessibilityLabel("Close letter").accessibilityFocused($closeFocused)
                        }
                        Rectangle().fill(Color(hex:0x9A8060).opacity(0.4)).frame(height:1)
                        ScrollView {
                            Text(LocalizedStringKey(letter.translations?[locale.language.languageCode?.identifier ?? "en"] ?? letter.text)).font(EunoraTheme.display(14.5)).lineSpacing(13.8).frame(maxWidth:.infinity,alignment:.leading).textSelection(.enabled)
                        }.frame(maxHeight:geo.size.height * 0.52).opacity(textVisible ? 1 : 0).mask(alignment:.top) { Rectangle().scaleEffect(y:textVisible ? 1 : 0,anchor:.top) }
                        Button(action:onHeart) {
                            HStack(spacing:8) { Text("♡").font(.system(size:16)); Text("This helped me"); if heartCount > 0 { Text("· \(heartCount)") } }
                                .font(EunoraTheme.body(13,weight:.bold)).padding(.horizontal,18).frame(minHeight:44)
                                .foregroundStyle(Color(hex:0x7A6040)).background(EunoraTheme.ink.opacity(0.06),in:Capsule()).overlay(Capsule().stroke(Color(hex:0x9A8050).opacity(0.3),lineWidth:1.5))
                        }.buttonStyle(.plain).frame(maxWidth:.infinity)
                        Text("You are never sailing alone.").font(EunoraTheme.body(13)).italic().foregroundStyle(Color(hex:0x9A8060)).frame(maxWidth:.infinity).padding(.top,16)
                    }.padding(.horizontal, min(36,max(16,(geo.size.width-320)/2))).padding(.vertical,28)
                        .background {
                            LinearGradient(colors:[EunoraTheme.parchment,EunoraTheme.parchmentDark],startPoint:.top,endPoint:.bottom)
                                .overlay(Canvas { ctx,size in
                                    var lines=Path()
                                    for y in stride(from:27.0,to:size.height,by:28) { lines.move(to:CGPoint(x:0,y:y)); lines.addLine(to:CGPoint(x:size.width,y:y)) }
                                    ctx.stroke(lines,with:.color(Color(hex:0x9A8250).opacity(0.18)),lineWidth:1)
                                })
                        }
                    rod
                }.foregroundStyle(EunoraTheme.ink).clipShape(RoundedRectangle(cornerRadius:20))
                    .shadow(color:EunoraTheme.navy.opacity(0.25),radius:35,y:28)
                    .frame(maxWidth:560).padding(EunoraTheme.pageInset)
                    .scaleEffect(y:unfolded ? 1 : 0.04,anchor:.top)
                    .rotation3DEffect(.degrees(unfolded ? 0 : 84),axis:(x:1,y:0,z:0),anchor:.top,perspective:0.7)
                    .opacity(unfolded ? 1 : 0)
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }.accessibilityAddTraits(.isModal)
            .task {
                withAnimation(reduceMotion ? nil : .timingCurve(0.34,1.1,0.64,1,duration:0.9)) { unfolded = true }
                do { try await Task.sleep(for:.milliseconds(reduceMotion ? 0 : 980)) } catch { return }
                withAnimation(reduceMotion ? nil : .easeOut(duration:0.8)) { textVisible = true }
                closeFocused = true
            }
    }
    private var rod: some View {
        RoundedRectangle(cornerRadius:8).fill(LinearGradient(stops:[.init(color:.white.opacity(0.3),location:0),.init(color:Color(hex:0xD4A040),location:0.1),.init(color:Color(hex:0x8B6010),location:0.35),.init(color:Color(hex:0xC89030),location:0.55),.init(color:Color(hex:0x7A5010),location:0.8),.init(color:.black.opacity(0.2),location:1)],startPoint:.top,endPoint:.bottom)).frame(height:16)
    }
}
