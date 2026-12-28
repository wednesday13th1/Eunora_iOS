import SwiftUI

struct AuthenticationView:View {
    let account:AccountStore
    let onClose:()->Void
    @State private var name=""
    @State private var password=""
    @State private var error:String?
    var body:some View {
        GeometryReader { geometry in
            ZStack {
                EunoraTheme.navy.opacity(0.3).ignoresSafeArea().onTapGesture(perform:onClose)
                ScrollView {
                    VStack(spacing:20) {
                        HStack { WebArtwork(name:"Anchor",width:34,height:34); Spacer(); Button("✕",action:onClose).frame(width:44,height:44).accessibilityLabel("Close") }
                        Text("Welcome back").font(EunoraTheme.display(30))
                        Text("Pick up your voyage where you left off.").font(EunoraTheme.body(14)).foregroundStyle(EunoraTheme.muted)
                        VStack(alignment:.leading,spacing:8) {
                            Text("SAILOR NAME").font(EunoraTheme.body(12,weight:.bold)).tracking(0.72)
                            TextField("Sailor name",text:$name).textContentType(.username).autocorrectionDisabled()
#if os(iOS)
                                .textInputAutocapitalization(.never)
#endif
                                .modifier(AuthInput())
                            Text("Signed up with an email before? You can type that email here instead.").font(EunoraTheme.body(12)).lineSpacing(5).foregroundStyle(EunoraTheme.muted)
                        }
                        VStack(alignment:.leading,spacing:8) {
                            Text("PASSWORD").font(EunoraTheme.body(12,weight:.bold)).tracking(0.72)
                            SecureField("Password",text:$password).textContentType(.password).modifier(AuthInput())
                        }
                        if let error { Text(error).font(EunoraTheme.body(13)).foregroundStyle(Color(hex:0x8A5A5A)).accessibilityIdentifier("auth-error") }
                        Button(account.busy ? "Logging in…" : "Log in") {
                            Task {
                                do { try await account.signIn(name:name,password:password); password=""; onClose() }
                                catch { self.error = error.localizedDescription }
                            }
                        }.buttonStyle(WebButtonStyle()).disabled(account.busy || name.trimmingCharacters(in:.whitespaces).isEmpty || password.isEmpty)
                        Text("Safe peer support, not a substitute for professional help.").font(EunoraTheme.body(12)).foregroundStyle(EunoraTheme.muted)
                    }.multilineTextAlignment(.center).padding(.horizontal,32).padding(.vertical,30)
                }.frame(maxWidth:420,maxHeight:min(geometry.size.height-48,660))
                    .background(LinearGradient(colors:[Color(hex:0xF8F3EE),EunoraTheme.foam],startPoint:.top,endPoint:.bottom),in:RoundedRectangle(cornerRadius:24))
                    .shadow(color:EunoraTheme.navy.opacity(0.25),radius:35,y:28).padding(EunoraTheme.pageInset)
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }.accessibilityAddTraits(.isModal)
    }
}
private struct AuthInput:ViewModifier {
    func body(content:Content)->some View {
        content.font(EunoraTheme.body(14)).padding(.horizontal,16).padding(.vertical,12).frame(minHeight:44)
            .background(.white.opacity(0.8),in:RoundedRectangle(cornerRadius:14))
            .overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.steel.opacity(0.28),lineWidth:1.5))
    }
}
