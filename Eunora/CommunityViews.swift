import SwiftUI

struct CrewView:View {
    let account:AccountStore
    let onLogin:()->Void
    @Bindable var draft:CrewDraft
    let viewportWidth:CGFloat
    var body:some View {
        VStack(spacing:0) {
            VStack(spacing:0) {
                WebText("ANONYMOUS CREW ROOMS",size:12,lineHeight:18,bold:true,color:0x5A7A82,tracking:2.4,centered:true).padding(.bottom,14)
                WebText(runs:[.init(text:"Find your "),.init(text:"crew",italic:true,color:0x5A7A92)],size:28,lineHeight:33.6).padding(.bottom,16)
                WebText("Pick a crew that fits how today feels. Every sailor here understands the storm.",size:15,lineHeight:25.5,color:0x6A8A98,centered:true).padding(.bottom,20)
                Button("Log in to join the conversation",action:onLogin).buttonStyle(WebButtonStyle(size:13,horizontal:24,vertical:10))
            }.padding(.bottom,44)
            if let error=draft.error {
                Text(error).font(EunoraTheme.body(13))
                Button("Try again") { Task { await draft.load(force:true) } }.buttonStyle(WebButtonStyle(secondary:true))
            }
            if let selected=draft.selected {
                CrewPreviewView(room:selected,onBack:{ draft.selected=nil },onLogin:onLogin)
            } else if !draft.rooms.isEmpty {
                CrewSlider(draft:draft,viewportWidth:viewportWidth,onLogin:onLogin)
            }
            VStack(spacing:0) {
                WebText("Visitors without an account can read the 6 newest messages of a crew. Only your sailor name is shown, never anything else about you.",size:12,lineHeight:19.2,color:0x6A8A98,centered:true)
                WebText("Peer support run by volunteers, not a substitute for professional help. Be kind",size:12,lineHeight:19.2,color:0x6A8A98,centered:true)
            }.padding(.top,24)
        }.padding(.horizontal,EunoraTheme.pageInset).padding(.top,100).padding(.bottom,130).frame(maxWidth:.infinity)
            .background(OceanLifeView()).background(LinearGradient(stops:[.init(color:Color(hex:0xF8F3EE),location:0),.init(color:EunoraTheme.sand,location:0.45),.init(color:EunoraTheme.foam,location:1)],startPoint:.top,endPoint:.bottom)).overlay(alignment:.bottom){OceanWaves(colors:[EunoraTheme.foam,EunoraTheme.sky,EunoraTheme.steel]).frame(height:110).allowsHitTesting(false)}
            .task { await draft.load() }
    }
}
struct CrewPreviewView:View {
    let room:CrewRoom
    let onBack:()->Void
    let onLogin:()->Void
    @State private var messages:[PreviewMessage] = []
    @State private var error:String?
    struct PreviewMessage:Decodable,Identifiable { let id:Int; let sailor_name:String?; let body:String; let created_at:String }
    var body:some View {
        VStack(spacing:0) {
            WebFlowLayout(gap:12) {
                Button("← All crews",action:onBack).font(EunoraTheme.body(13,weight:.bold)).foregroundStyle(EunoraTheme.deep).frame(minHeight:34).contentShape(Rectangle().inset(by:-5))
                WebArtwork(name:CrewArtwork.asset(room.emoji),width:23,height:23)
                VStack(alignment:.leading,spacing:0) { Text(room.name).font(EunoraTheme.body(14,weight:.bold));Text("\(room.members) sailors").font(EunoraTheme.body(11)).foregroundStyle(EunoraTheme.muted) }.frame(minWidth:140,alignment:.leading)
                Button("Join crew",action:onLogin).buttonStyle(CrewPillStyle())
            }.padding(.horizontal,20).padding(.vertical,14).background(LinearGradient(colors:[EunoraTheme.sand.opacity(0.6),EunoraTheme.sky.opacity(0.6)],startPoint:.leading,endPoint:.trailing))
                .overlay(alignment:.bottom){Rectangle().fill(EunoraTheme.steel.opacity(0.15)).frame(height:1)}
            WebText("Be kind, and keep numbers (weights, calories, sizes) out of the chat. The Lighthouse section has more help.",size:12.5,lineHeight:19.375,color:0x5A4020)
                .padding(.horizontal,14).padding(.vertical,10).background(EunoraTheme.gold.opacity(0.1),in:RoundedRectangle(cornerRadius:14)).overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.gold.opacity(0.28),lineWidth:1)).padding(.horizontal,20).padding(.top,14)
            VStack(alignment:.leading,spacing:14) {
                if messages.isEmpty && error == nil { WebText("It's quiet in here. Say hello",size:14,lineHeight:21,color:0x8A9AAA,centered:true) }
                if let error { Text(error).foregroundStyle(EunoraTheme.muted) }
                ForEach(messages) { message in
                    VStack(alignment:.leading,spacing:4) {
                        Text(message.sailor_name ?? "Sailor").font(EunoraTheme.body(11,weight:.bold))
                        WebText(message.body,size:14,lineHeight:21.7).padding(.horizontal,14).padding(.vertical,10).background(.white.opacity(0.7),in:RoundedRectangle(cornerRadius:18)).overlay(RoundedRectangle(cornerRadius:18).stroke(EunoraTheme.steel.opacity(0.2),lineWidth:1))
                    }.frame(maxWidth:.infinity,alignment:.leading)
                }
                CrewVisitorGate(onLogin:onLogin)
            }.padding(.horizontal,20).padding(.top,20).padding(.bottom,8)
            HStack(spacing:10) {
                WebText("Log in to join the conversation.",size:13,lineHeight:19.5,color:0x6A8A98)
                Button("Log in",action:onLogin).buttonStyle(CrewPillStyle())
            }.padding(.horizontal,16).padding(.vertical,14).background(Color(hex:0xF8F3EE).opacity(0.4)).overlay(alignment:.top){Rectangle().fill(EunoraTheme.steel.opacity(0.12)).frame(height:1)}
        }.buttonStyle(.plain).frame(maxWidth:760).background(.white.opacity(0.65),in:RoundedRectangle(cornerRadius:24)).clipShape(RoundedRectangle(cornerRadius:24)).overlay(RoundedRectangle(cornerRadius:24).stroke(EunoraTheme.steel.opacity(0.22),lineWidth:1.5)).shadow(color:EunoraTheme.navy.opacity(0.08),radius:20,y:8)
        .task(id:room.id) {
            do {
                let body = try JSONEncoder().encode(["p_room":room.id])
                let data = try await EunoraService.shared.request("/rest/v1/rpc/preview_room_messages",method:"POST",body:body)
                let result = try JSONDecoder().decode([PreviewMessage].self,from:data)
                guard !Task.isCancelled else { return }; messages = result
            } catch { if !Task.isCancelled { self.error = "Couldn't load the messages. Please try again." } }
        }
    }
}

struct VisitorNotebookView:View {
    let onLogin:()->Void
    var body:some View {
        VStack(spacing:0) {
            WebText("My Notebook",size:24,lineHeight:36,serif:true,centered:true,heading:true).padding(.bottom,6)
            HStack(alignment:.top,spacing:4) { WebArtwork(name:"icon-lock",width:18,height:18);WebText("Plan your day and write down your thoughts. Only you can see your notebook.",size:14,lineHeight:23.1,color:0x6A8A98,centered:true) }.padding(.bottom,18)
            VStack(spacing:14) {
                WebText("Create a free account to plan your day and keep a private journal.",size:14.5,lineHeight:23.2,color:0x5A4020,centered:true)
                Button("Log in or sign up",action:onLogin).buttonStyle(WebButtonStyle(size:14,horizontal:24,vertical:10))
            }.padding(.top,10).padding(.bottom,6)
        }.padding(24).frame(maxWidth:560).background(.white.opacity(0.72),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.28),lineWidth:1.5))
            .padding(.horizontal,24).padding(.top,100).padding(.bottom,150).frame(maxWidth:.infinity).background(SectionSkyView(kind:.notebook)).background(OceanLifeView()).overlay(alignment:.bottom){OceanWaves(colors:[EunoraTheme.steel,Color(hex:0x7A9AB0),EunoraTheme.deep]).frame(height:110).allowsHitTesting(false)}.background(LinearGradient(colors:[Color(hex:0xF8F3EE),Color(hex:0xE6EDEF),EunoraTheme.sky],startPoint:.top,endPoint:.bottom))
    }
}
struct CommentBoxView:View {
    let onLogin:()->Void
    @State private var comment=""
    @FocusState private var commentFocused:Bool
    var body:some View {
        VStack(spacing:24) {
            VStack(spacing:0) {
                WebArtwork(name:"icon-heartLetter",width:42,height:42).padding(.bottom,6)
                WebText("Anonymous Comment Box",size:22,lineHeight:33,serif:true,centered:true,heading:true).padding(.bottom,6)
                WebText("Got an idea, a thought or something we could do better? Drop it in. Nobody can see who wrote it.",size:14,lineHeight:23.1,color:0x6A8A98,centered:true).padding(.bottom,16)
                TextField("Write your comment here…",text:$comment,axis:.vertical).focused($commentFocused).onChange(of:commentFocused) { _,focused in if focused { commentFocused=false; onLogin() } }.lineLimit(4...6).font(EunoraTheme.body(14.5))
                    .padding(14).background(.white.opacity(0.95),in:RoundedRectangle(cornerRadius:14))
                    .overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.steel.opacity(0.5),lineWidth:1.5))
                    .onChange(of:comment) { _,value in if value.count > 1000 { comment = String(value.prefix(1000)) } }
                    .accessibilityLabel("Your comment")
                Button("Send anonymously",action:onLogin).buttonStyle(WebButtonStyle(size:14,horizontal:28,vertical:11)).padding(.top,10)
                WebText("We cannot reply to anonymous comments. If you need support right now, please see the Lighthouse section below.",size:12.5,lineHeight:20,color:0x8A9AAA,centered:true).padding(.top,14)
            }.padding(.horizontal,24).padding(.vertical,26).frame(maxWidth:480).background(.white.opacity(0.78),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.28),lineWidth:1.5))
            VStack(spacing:0) {
                WebArtwork(name:"icon-compass",width:42,height:42).padding(.bottom,6)
                WebText("Stay connected",size:22,lineHeight:33,serif:true,centered:true,heading:true).padding(.bottom,6)
                WebText("Support Eunora, follow along or just say hello.",size:14,lineHeight:23.1,color:0x6A8A98,centered:true).padding(.bottom,16)
                VStack(spacing:10) {
                    ForEach([("Support our crowdfunding","icon-blueHeart"),("Follow us on Instagram","icon-phone"),("Email us","icon-letter")],id:\.0) { label,asset in
                        HStack(spacing:12) {
                            WebArtwork(name:asset,width:28,height:28).frame(width:34)
                            VStack(alignment:.leading,spacing:0) { Text(label).font(EunoraTheme.body(14.5,weight:.bold)); Text("Coming soon").font(EunoraTheme.body(12.5,weight:.semibold)).opacity(0.9) }.frame(maxWidth:.infinity,alignment:.leading)
                        }.foregroundStyle(EunoraTheme.deep).padding(.horizontal,18).padding(.vertical,12).background(EunoraTheme.steel.opacity(0.35),in:RoundedRectangle(cornerRadius:16))
                    }
                }
            }.padding(.horizontal,24).padding(.vertical,26).frame(maxWidth:480).background(.white.opacity(0.78),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.28),lineWidth:1.5))
        }.multilineTextAlignment(.center).padding(.horizontal,24).padding(.top,90).padding(.bottom,140).frame(maxWidth:.infinity).background(SectionSkyView(kind:.comment)).background(OceanLifeView(commentOnly:true)).overlay(alignment:.bottom){OceanWaves(colors:[EunoraTheme.foam,EunoraTheme.sky,EunoraTheme.steel]).frame(height:100).allowsHitTesting(false)}.background(LinearGradient(stops:[.init(color:Color(hex:0xF8F3EE),location:0),.init(color:Color(hex:0xF3ECE4),location:0.6),.init(color:Color(hex:0xE9E4DC),location:1)],startPoint:.top,endPoint:.bottom))
    }
}

struct CrewPillStyle:ButtonStyle {
    func makeBody(configuration:Configuration)->some View {
        configuration.label.font(EunoraTheme.body(12,weight:.bold)).foregroundStyle(.white).frame(minHeight:18).padding(.horizontal,17).padding(.vertical,8).background{WebPrimaryGradient().clipShape(Capsule())}.contentShape(Rectangle().inset(by:-5))
    }
}
private struct CrewVisitorGate:View {
    let onLogin:()->Void
    var body:some View {
        ZStack {
            VStack(spacing:14) {
                ForEach(0..<4,id:\.self) { index in
                    HStack(alignment:.top,spacing:10) {
                        if index == 1 {Spacer(minLength:0)}
                        if index != 1 { Circle().fill(EunoraTheme.steel.opacity(0.5)).frame(width:34,height:34) }
                        GeometryReader { geo in
                            VStack(alignment:.leading,spacing:6) {
                                Capsule().fill(EunoraTheme.steel.opacity(0.5)).frame(width:70,height:9)
                                RoundedRectangle(cornerRadius:16).fill(EunoraTheme.steel.opacity(0.35)).frame(height:42)
                            }.frame(width:geo.size.width*[0.62,0.48,0.70,0.40][index],alignment:.leading)
                        }.frame(height:57)
                        if index == 1 { Circle().fill(EunoraTheme.steel.opacity(0.5)).frame(width:34,height:34) }
                    }
                }
            }.blur(radius:5).opacity(0.7).accessibilityHidden(true)
            LinearGradient(stops:[.init(color:.clear,location:0),.init(color:Color(hex:0xF8F3EE).opacity(0.92),location:0.38),.init(color:Color(hex:0xF8F3EE).opacity(0.92),location:1)],startPoint:.top,endPoint:.bottom)
            VStack(spacing:0) {
                WebText("Want to keep reading?",size:20,lineHeight:30,serif:true,centered:true).padding(.bottom,6)
                WebText("Make a free account to see the whole conversation and join in. No email needed.",size:13.5,lineHeight:21.6,color:0x5A7A92,centered:true).padding(.bottom,14)
                Button("Create a free account",action:onLogin).buttonStyle(WebButtonStyle(size:13.5,horizontal:26,vertical:10))
                Button("I already have an account",action:onLogin).font(EunoraTheme.body(12.5)).underline().foregroundStyle(EunoraTheme.deep).padding(.top,10).contentShape(Rectangle().inset(by:-12))
            }.padding(.horizontal,22).padding(.vertical,20).background(.white.opacity(0.95),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(EunoraTheme.steel.opacity(0.35),lineWidth:1.5)).shadow(color:EunoraTheme.navy.opacity(0.12),radius:15,y:10).padding(12)
        }.frame(minHeight:270).padding(.top,4)
    }
}
enum CrewArtwork {
    static func asset(_ emoji:String?)->String {
        switch emoji?.replacingOccurrences(of:"\u{FE0F}",with:"") {
        case "🌅": "icon-sunset"
        case "🎉": "icon-party"
        case "🌧": "icon-lightning"
        case "🫂","💙": "icon-blueHeart"
        case "🌊": "icon-wave2"
        case "🐚": "icon-seashell"
        case "🐢": "icon-turtle"
        default: "icon-anchor"
        }
    }
}
