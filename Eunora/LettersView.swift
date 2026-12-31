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
            .background(LinearGradient(stops:[.init(color:EunoraTheme.foam,location:0),.init(color:EunoraTheme.sky,location:0.45),.init(color:EunoraTheme.steel,location:1)],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.bottom) { SeabedView().frame(height:90) }
            .overlay(alignment:.bottom) { OceanWaves(colors:[EunoraTheme.steel,Color(hex:0x7A9AB0),EunoraTheme.deep]).frame(height:100).allowsHitTesting(false) }
            .task { await store.load() }
    }
}
struct BottleView:View {
    let letter:WebLetter
    let onOpen:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.eunoraMotionActive) private var motionActive
    @Environment(\.scenePhase) private var scenePhase
    @State private var popping=false
    @State private var visible=false
    @State private var started=Date.now
    @State private var popStarted=Date.now
    @State private var openTask:Task<Void,Never>?
    private var bottleAsset:String { "bottle-\((["#4e7d70","#3d6878","#4a6875","#7d6040","#3d6880","#4a5878"].firstIndex(of:letter.glassColor) ?? 0)+1)" }
    var body:some View {
        Button {
            guard !popping else { return }
            popping=true;popStarted = .now
            openTask=Task { @MainActor in
                do { try await Task.sleep(for:.milliseconds(reduceMotion ? 0 : 1420)) } catch { return }
                guard !Task.isCancelled else { return };onOpen()
                do { try await Task.sleep(for:.milliseconds(reduceMotion ? 0 : 2580)) } catch { return }
                popping=false
            }
        } label:{
            TimelineView(.animation(minimumInterval:1/60,paused:reduceMotion || !visible || !motionActive || scenePhase != .active)) { context in
                let elapsed=context.date.timeIntervalSince(popStarted)
                let cork=WebMotionSampling.cork(at:elapsed),shake=WebMotionSampling.shake(at:elapsed)
                let p=max(0,context.date.timeIntervalSince(started)-(letter.floatDelay ?? Double(max(0,letter.id-1))*0.3)).truncatingRemainder(dividingBy:4)/4
                let idle=WebMotion.easeInOut(p < 0.5 ? p*2 : (1-p)*2)
                VStack(spacing:0) {
                    ZStack(alignment:.top) {
                        WebArtwork(name:bottleAsset,width:64,height:185).offset(y:24)
                        WebArtwork(name:"bottle-cork",width:20,height:24)
                            .rotationEffect(.degrees(popping && !reduceMotion ? cork.angle : 0),anchor:.bottom)
                            .offset(x:popping && !reduceMotion ? cork.x : 0,y:-2+(popping && !reduceMotion ? cork.y : 0))
                            .opacity(!popping || reduceMotion ? 1 : elapsed < 0.42 ? cork.opacity : 0)
                    }.frame(width:64,height:209)
                    WebText(letter.name,size:13,lineHeight:19.5,bold:true,centered:true).padding(.top,10)
                    WebText(letter.preview,size:11,lineHeight:15.4,color:0x6A8A98,centered:true).frame(maxWidth:130).padding(.top,4)
                }.rotationEffect(.degrees(reduceMotion ? 0 : popping ? shake.angle : -2.5+5*idle))
                    .offset(x:popping && !reduceMotion ? shake.x : 0,y:popping || reduceMotion ? 0 : -9*idle)
            }
        }.buttonStyle(.plain).accessibilityLabel("Read letter from \(letter.name)")
            .onScrollVisibilityChange(threshold:0.01) { visible=$0;if !$0 { openTask?.cancel();popping=false } }
            .onDisappear { visible=false;openTask?.cancel();popping=false }
    }
}

struct LetterScrollView:View {
    let letter:WebLetter
    let onClose:()->Void
    var heartCount:Int=0
    var onHeart:()->Void={}
    /// A clock override for deterministic motion captures; the production root leaves it nil.
    var captureTime:Double?=nil
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var started=Date.now
    @State private var opened=false
    @State private var textVisible=false
    @State private var textHeight:CGFloat=200
    @AccessibilityFocusState private var closeFocused:Bool
    var body:some View {
        TimelineView(.animation(minimumInterval:1/60,paused:opened || reduceMotion || captureTime != nil || scenePhase != .active)) { timeline in
            let elapsed=captureTime ?? timeline.date.timeIntervalSince(started)
            let isOpen=reduceMotion || (captureTime.map{$0 >= 0.98} ?? opened)
            let frame=reduceMotion || isOpen ? WebMotionFrame() : WebMotionSampling.letter(at:elapsed)
            GeometryReader { geo in
                ZStack {
                    EunoraTheme.navy.opacity(0.3).ignoresSafeArea().onTapGesture(perform:onClose)
                    VStack(spacing:0) {
                        rod
                        VStack(alignment:.leading,spacing:0) {
                            HStack(spacing:12) {
                                WebArtwork(name:"icon-heartLetter",width:20,height:20).frame(width:36,height:36)
                                    .background(RadialGradient(colors:[Color(hex:0xCC0000),Color(hex:0x660000)],center:UnitPoint(x:0.4,y:0.35),startRadius:0,endRadius:24),in:Circle())
                                    .shadow(color:.black.opacity(0.25),radius:4,y:2)
                                VStack(alignment:.leading,spacing:2) {
                                    WebText(letterTitle,size:18,lineHeight:27,serif:true,bold:true,color:0x3A2A1A)
                                    WebText("FOUND WASHED ASHORE",size:11,lineHeight:16.5,color:0x9A8060,tracking:0.88)
                                }
                                Spacer(minLength:0)
                            }.padding(.bottom,20)
                            LetterDivider().stroke(Color(hex:0x9A8060).opacity(0.4),lineWidth:1.5)
                                .frame(height:max(1,(min(560,geo.size.width-48)-72)/40)).padding(.bottom,18)
                            if isOpen {
                                ScrollView {
                                    SelectableWebText(text:letter.translations?[locale.language.languageCode?.identifier ?? "en"] ?? letter.text)
                                        .onGeometryChange(for:CGFloat.self) { $0.size.height } action:{ value in
                                            guard abs(textHeight-value)>0.5 else { return }
                                            var transaction=Transaction(animation:nil);transaction.disablesAnimations=true
                                            withTransaction(transaction) { textHeight=value }
                                        }
                                }.scrollEdgeEffectHidden().frame(height:min(textHeight,min(geo.size.height*0.52,max(80,geo.size.height-360))))
                                    .opacity(captureTime.map{WebMotion.bezier(($0-1.08)/0.8,0,0,0.58,1)} ?? (textVisible ? 1 : 0))
                                    .mask(alignment:.top) { Rectangle().scaleEffect(y:captureTime.map{WebMotion.bezier(($0-1.08)/0.8,0,0,0.58,1)} ?? (textVisible ? 1 : 0),anchor:.top) }
                                Button(action:onHeart) {
                                    HStack(spacing:8) { Text("♡").font(.system(size:16));Text("This helped me");if heartCount>0 {Text("· \(heartCount)")} }
                                        .font(EunoraTheme.body(13,weight:.bold)).padding(.horizontal,18).padding(.vertical,8)
                                        .foregroundStyle(Color(hex:0x7A6040)).background(EunoraTheme.ink.opacity(0.06),in:Capsule())
                                        .overlay(Capsule().stroke(Color(hex:0x9A8050).opacity(0.3),lineWidth:1.5)).frame(minHeight:44)
                                }.buttonStyle(.plain).frame(maxWidth:.infinity).padding(.top,16)
                                HStack(spacing:4) { Text("You are never sailing alone.").font(EunoraTheme.body(13)).italic();WebArtwork(name:"AnchorImage",width:16,height:16) }
                                    .foregroundStyle(Color(hex:0x9A8060)).frame(maxWidth:.infinity).padding(.top,16)
                                    .overlay(alignment:.top) { Line().stroke(Color(hex:0x9A8050).opacity(0.3),style:StrokeStyle(lineWidth:1,dash:[4,3])) }.padding(.top,22)
                            } else { Color.clear.frame(height:200) }
                        }.padding(.horizontal,36).padding(.vertical,28)
                            .background {
                                LinearGradient(colors:[EunoraTheme.parchment,EunoraTheme.parchmentDark],startPoint:.top,endPoint:.bottom)
                                    .overlay(Canvas { ctx,size in
                                        var lines=Path()
                                        for distance in stride(from:27.0,to:size.height,by:28) { let y=size.height-distance-0.5;lines.move(to:CGPoint(x:0,y:y));lines.addLine(to:CGPoint(x:size.width,y:y)) }
                                        ctx.stroke(lines,with:.color(Color(hex:0x9A8250).opacity(0.18)),lineWidth:1)
                                    })
                            }
                        rod
                    }.foregroundStyle(EunoraTheme.ink)
                        .clipShape(LetterPaperClip(radius:frame.radius,fraction:frame.radiusFraction))
                        .overlay(alignment:.topTrailing) {
                            Button(action:onClose) { Text("×").font(.system(size:17)).foregroundStyle(Color(hex:0x6A5030)).frame(width:30,height:30).background(EunoraTheme.ink.opacity(0.08),in:Circle()).frame(width:44,height:44) }
                                .padding(.top,15).padding(.trailing,13).accessibilityLabel("Close letter").accessibilityFocused($closeFocused)
                        }
                        .shadow(color:EunoraTheme.navy.opacity(0.25),radius:35,y:28)
                        .frame(maxWidth:560).modifier(WebLetterProjection(frame:frame)).opacity(frame.opacity).padding(EunoraTheme.pageInset)
                }.frame(maxWidth:.infinity,maxHeight:.infinity)
            }
        }.accessibilityAddTraits(.isModal)
            .task {
                guard captureTime == nil else { return }
                started = .now
                do { try await Task.sleep(for:.milliseconds(reduceMotion ? 0 : 980)) } catch { return }
                opened=true;closeFocused=true
                do { try await Task.sleep(for:.milliseconds(reduceMotion ? 0 : 100)) } catch { return }
                withAnimation(reduceMotion ? nil : .timingCurve(0,0,0.58,1,duration:0.8)) { textVisible=true }
            }
    }
    private var letterTitle:String {
        let bundle=Bundle.main.path(forResource:locale.language.languageCode?.identifier ?? "en",ofType:"lproj").flatMap(Bundle.init(path:)) ?? .main
        return bundle.localizedString(forKey:"A letter from {name}",value:"A letter from {name}",table:nil).replacingOccurrences(of:"{name}",with:letter.name)
    }
    private var rod:some View {
        RoundedRectangle(cornerRadius:8).fill(LinearGradient(stops:[.init(color:.white.opacity(0.3),location:0),.init(color:Color(hex:0xD4A040),location:0.1),.init(color:Color(hex:0x8B6010),location:0.35),.init(color:Color(hex:0xC89030),location:0.55),.init(color:Color(hex:0x7A5010),location:0.8),.init(color:.black.opacity(0.2),location:1)],startPoint:.top,endPoint:.bottom)).frame(height:16)
            .shadow(color:.black.opacity(0.25),radius:5,y:3)
    }
}
private struct LetterDivider:Shape {
    func path(in rect:CGRect)->Path {
        var path=Path();path.move(to:CGPoint(x:0,y:6))
        path.addCurve(to:CGPoint(x:180,y:6),control1:CGPoint(x:60,y:0),control2:CGPoint(x:120,y:12))
        path.addCurve(to:CGPoint(x:360,y:6),control1:CGPoint(x:240,y:0),control2:CGPoint(x:300,y:12))
        path.addCurve(to:CGPoint(x:480,y:6),control1:CGPoint(x:420,y:0),control2:CGPoint(x:480,y:12))
        return path.applying(CGAffineTransform(scaleX:rect.width/480,y:rect.height/12))
    }
}
private struct Line:Shape { func path(in rect:CGRect)->Path { var path=Path();path.move(to:.zero);path.addLine(to:CGPoint(x:rect.width,y:0));return path } }

private struct LetterPaperClip:Shape {
    let radius:Double
    let fraction:Double
    func path(in rect:CGRect)->Path {
        Path(roundedRect:rect,cornerSize:CGSize(width:min(rect.width/2,radius+fraction*rect.width),height:min(rect.height/2,radius+fraction*rect.height)))
    }
}
