import SwiftUI

struct CrewView:View {
    let account:AccountStore
    let onLogin:()->Void
    @Bindable var draft:CrewDraft
    let viewportWidth:CGFloat
    var body:some View {
        VStack(spacing:28) {
            SectionHeading(eyebrow:"Anonymous crew rooms",title:"Find your",emphasis:"crew",detail:"Pick a crew that fits how today feels. Every sailor here understands the storm.")
            Button("Log in to join the conversation",action:onLogin).buttonStyle(WebButtonStyle())
            if let error=draft.error {
                Text(error).font(EunoraTheme.body(13))
                Button("Try again") { Task { await draft.load(force:true) } }.buttonStyle(WebButtonStyle(secondary:true))
            }
            if let selected=draft.selected {
                CrewPreviewView(room:selected,onBack:{ draft.selected=nil },onLogin:onLogin)
            } else if !draft.rooms.isEmpty {
                CrewSlider(draft:draft,viewportWidth:viewportWidth,onLogin:onLogin)
            }
            Text("Visitors without an account can read the 6 newest messages of a crew. Only your sailor name is shown, never anything else about you.").font(EunoraTheme.body(12)).lineSpacing(6)
            Text("Peer support run by volunteers, not a substitute for professional help. Be kind").font(EunoraTheme.body(12)).foregroundStyle(EunoraTheme.muted)
        }.padding(.horizontal,EunoraTheme.pageInset).padding(.top,100).padding(.bottom,130).frame(maxWidth:.infinity)
            .background(LinearGradient(colors:[Color(hex:0xF8F3EE),EunoraTheme.sand,EunoraTheme.foam],startPoint:.top,endPoint:.bottom))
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
        VStack(alignment:.leading,spacing:20) {
                Button("← All crews",action:onBack).frame(minHeight:44)
                HStack { Text(room.name).font(EunoraTheme.body(16,weight:.bold)); Spacer(); Text("\(room.members) sailors").font(EunoraTheme.body(12)) }
                Button("Join crew",action:onLogin).buttonStyle(WebButtonStyle())
                Text(room.description).font(EunoraTheme.body(14)).lineSpacing(6)
                if messages.isEmpty && error == nil { Text("It's quiet in here. Say hello").font(EunoraTheme.body(14)).frame(maxWidth:.infinity,minHeight:120) }
                if let error { Text(error).foregroundStyle(EunoraTheme.muted) }
                ForEach(messages) { message in
                    VStack(alignment:.leading,spacing:8) {
                        Text(message.sailor_name ?? "Sailor").font(EunoraTheme.body(12,weight:.bold))
                        Text(message.body).font(EunoraTheme.body(14)).lineSpacing(5)
                    }.frame(maxWidth:.infinity,alignment:.leading).modifier(WebCard())
                }
                VStack(spacing:12) {
                    Text("Want to keep reading?").font(EunoraTheme.body(16,weight:.bold))
                    Text("Make a free account to see the whole conversation and join in. No email needed.").font(EunoraTheme.body(14)).lineSpacing(6)
                    Button("Create a free account",action:onLogin).buttonStyle(WebButtonStyle())
                    Button("I already have an account",action:onLogin).buttonStyle(WebButtonStyle(secondary:true))
                }.multilineTextAlignment(.center)
            }.modifier(WebCard()).task(id:room.id) {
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
        VStack(spacing:18) {
            Text("My Notebook").font(EunoraTheme.display(28))
            Text("Plan your day and write down your thoughts. Only you can see your notebook.").font(EunoraTheme.body(14)).lineSpacing(6)
            VisitorNote(text:"Create a free account to plan your day and keep a private journal.",onLogin:onLogin)
        }.multilineTextAlignment(.center).padding(EunoraTheme.pageInset).padding(.vertical,76).frame(maxWidth:.infinity).background(EunoraTheme.foam)
    }
}
struct CommentBoxView:View {
    let onLogin:()->Void
    @State private var comment=""
    @FocusState private var commentFocused:Bool
    var body:some View {
        VStack(spacing:26) {
            VStack(spacing:16) {
                WebArtwork(name:"Heartletter",width:42,height:42)
                Text("Anonymous Comment Box").font(EunoraTheme.display(28))
                Text("Got an idea, a thought or something we could do better? Drop it in. Nobody can see who wrote it.").font(EunoraTheme.body(14)).lineSpacing(7)
                TextField("Write your comment here…",text:$comment,axis:.vertical).focused($commentFocused).onChange(of:commentFocused) { _,focused in if focused { commentFocused=false; onLogin() } }.lineLimit(4...6).font(EunoraTheme.body(14))
                    .padding(14).background(.white.opacity(0.95),in:RoundedRectangle(cornerRadius:14))
                    .overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.steel.opacity(0.5),lineWidth:1.5))
                    .onChange(of:comment) { _,value in if value.count > 1000 { comment = String(value.prefix(1000)) } }
                    .accessibilityLabel("Your comment")
                Button("Send anonymously",action:onLogin).buttonStyle(WebButtonStyle())
                Text("We cannot reply to anonymous comments. If you need support right now, please see the Lighthouse section below.").font(EunoraTheme.body(12)).lineSpacing(6).foregroundStyle(EunoraTheme.muted)
            }.modifier(WebCard())
            VStack(spacing:14) {
                Text("Stay connected").font(EunoraTheme.display(28))
                Text("Support Eunora, follow along or just say hello.").font(EunoraTheme.body(14))
                ForEach(["Support our crowdfunding","Follow us on Instagram","Email us"],id:\.self) { text in
                    HStack { Text(text); Spacer(); Text("Coming soon").font(EunoraTheme.body(11)).foregroundStyle(EunoraTheme.muted) }.font(EunoraTheme.body(13)).padding(.vertical,10)
                }
            }.modifier(WebCard())
        }.multilineTextAlignment(.center).padding(EunoraTheme.pageInset).padding(.vertical,76).frame(maxWidth:.infinity).background(EunoraTheme.foam)
    }
}
