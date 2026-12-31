import SwiftUI

struct AuthenticationView:View {
    enum Mode { case login,join,reset }
    let account:AccountStore
    let onClose:()->Void
    var onHelp:(()->Void)?
    var reason:String?
    @State private var mode:Mode
    @State private var who=""
    @State private var name=Self.suggestName()
    @State private var password=""
    @State private var confirm=""
    @State private var code=""
    @State private var month=0
    @State private var year=0
    @State private var agree=false
    @AppStorage("eunora-under13") private var blocked=false
    @State private var error:String?
    @State private var infoKind:String?
    @State private var contentHeight:CGFloat=600
    init(account:AccountStore,initialMode:Mode = .login,reason:String?=nil,onHelp:(()->Void)?=nil,onClose:@escaping()->Void) {
        self.account=account;self.onClose=onClose;self.onHelp=onHelp;self.reason=reason;_mode=State(initialValue:initialMode)
    }
    var body:some View {
        GeometryReader { geometry in
            ZStack {
                EunoraTheme.navy.opacity(0.3).ignoresSafeArea().onTapGesture(perform:onClose)
                ScrollView {
                    VStack(spacing:0) {
                        authHeader
                        if mode != .reset {
                            HStack(spacing:0) {
                                modeButton("Log in",.login);modeButton("Sign up",.join)
                            }.padding(4).background(EunoraTheme.steel.opacity(0.16),in:Capsule()).padding(.bottom,20)
                        }
                        if mode == .join && blocked {
                            VStack(alignment:.leading,spacing:8) {
                                Text("Eunora is for people aged 13 and older.").font(EunoraTheme.body(14.5,weight:.bold))
                                Text("We are sorry, we cannot make an account for you. We did not save anything about you. If you are struggling, please talk to a parent, a teacher or a doctor you trust, or use the Get help now button for a helpline.").font(EunoraTheme.body(14.5)).lineSpacing(7)
                            }.padding(.horizontal,18).padding(.vertical,16).background(EunoraTheme.steel.opacity(0.14),in:RoundedRectangle(cornerRadius:16)).accessibilityIdentifier("under-age-notice")
                        } else {
                            authForm
                        }
                        WebText("Peer support run by volunteers, not a substitute for professional help.",size:11.5,lineHeight:18.4,color:0x8A9AAA,centered:true).padding(.top,18)
                        helpLink
                    }.padding(.horizontal,33.5).padding(.top,37.5).padding(.bottom,31.5)
                        .onGeometryChange(for:CGFloat.self) { $0.size.height } action: { contentHeight=$0 }
                }.scrollEdgeEffectHidden().frame(maxWidth:420).frame(height:min(contentHeight,min(geometry.size.height-48,geometry.size.height*0.94)))
                    .background(LinearGradient(colors:[Color(hex:0xF8F3EE),EunoraTheme.foam],startPoint:.top,endPoint:.bottom),in:RoundedRectangle(cornerRadius:24))
                    .clipShape(RoundedRectangle(cornerRadius:24))
                    .overlay(RoundedRectangle(cornerRadius:24).strokeBorder(EunoraTheme.steel.opacity(0.25),lineWidth:1.5))
                    .overlay(alignment:.topTrailing) { Button("✕",action:onClose).font(.system(size:20)).foregroundStyle(Color(hex:0x8AA4B0)).frame(width:44,height:44).padding(.top,3).padding(.trailing,5).accessibilityLabel("Close") }
                    .shadow(color:EunoraTheme.navy.opacity(0.25),radius:35,y:28).padding(EunoraTheme.pageInset)
                if let infoKind { InformationView(kind:infoKind,onClose:{self.infoKind=nil}) }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }.buttonStyle(.plain).accessibilityAddTraits(.isModal)
#if os(iOS)
        .textInputAutocapitalization(.never)
#endif
        .onChange(of:name) { _,value in name=String(value.filter { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_") }.prefix(20)) }
        .onChange(of:code) { _,value in code=value.uppercased() }
        .environment(\.openURL,OpenURLAction { url in
            if url.scheme == "eunora-info" { infoKind=url.host;return .handled };return .systemAction
        })
    }
    private var authHeader:some View {
        VStack(spacing:0) {
            WebArtwork(name:"Anchor",width:34,height:34).padding(.bottom,10)
            if let reason {
                HStack(alignment:.top,spacing:6) { WebArtwork(name:"icon-lock",width:16,height:16);WebText(reason,size:13.5,lineHeight:20.925,color:0x5A4020) }
                    .padding(.horizontal,14).padding(.vertical,10).background(EunoraTheme.gold.opacity(0.12),in:RoundedRectangle(cornerRadius:14)).overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1)).padding(.bottom,14)
            }
            WebText(runs:[WebTextRun(text:mode == .login ? "Welcome " : mode == .join ? "Join the " : "Reset your "),WebTextRun(text:mode == .login ? "back" : mode == .join ? "crew" : "password",italic:true)],size:30,lineHeight:36)
            WebText(mode == .login ? "Pick up your voyage where you left off." : mode == .join ? "Save your XP and quests, and chat with the crew." : "Use the recovery code you saved when you joined.",size:14,lineHeight:22.4,color:0x6A8A98,centered:true).padding(.top,10)
        }.padding(.bottom,22)
    }
    private var authForm:some View {
        VStack(alignment:.leading,spacing:14) {
            nameFields
            if mode == .reset {
                field("Recovery code") { TextField("XXXX-XXXX-XXXX-XXXX-XXXX",text:$code).font(.system(size:14,design:.monospaced)).autocorrectionDisabled().modifier(AuthInput()).accessibilityLabel("Recovery code") }
            }
            passwordFields
            joinFields
            if let error {
                Text(error).font(EunoraTheme.body(13)).lineSpacing(6).foregroundStyle(Color(hex:0x8A5A5A)).padding(.horizontal,14).padding(.vertical,9).frame(maxWidth:.infinity,alignment:.leading).background(Color(hex:0x8A5A5A).opacity(0.08),in:RoundedRectangle(cornerRadius:12)).accessibilityIdentifier("auth-error")
            }
            submitButton
            if mode == .login { Button("Forgot your password?") { mode = .reset;error=nil }.font(EunoraTheme.body(13)).underline().foregroundStyle(EunoraTheme.deep).frame(maxWidth:.infinity,minHeight:19.5).contentShape(Rectangle().inset(by:-12.25)) }
            if mode == .reset { Button("Back to log in") { mode = .login;error=nil }.font(EunoraTheme.body(13)).underline().foregroundStyle(EunoraTheme.deep).frame(maxWidth:.infinity,minHeight:19.5).contentShape(Rectangle().inset(by:-12.25)) }
        }
    }
    @ViewBuilder private var nameFields:some View {
        if mode == .join {
            field("Your sailor name") {
                HStack(spacing:8) {
                    TextField("",text:$name).accessibilityLabel("Your sailor name").modifier(AuthInput()).textContentType(.username).autocorrectionDisabled()
                    Button { name=Self.suggestName() } label:{ WebArtwork(name:"icon-shimmer",width:20.8,height:20.8).padding(.horizontal,14).frame(minHeight:48).background(.white.opacity(0.8),in:RoundedRectangle(cornerRadius:14)).overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.steel.opacity(0.28),lineWidth:1.5)) }.accessibilityLabel("Suggest another name")
                }
                hint("You log in with this name, and it is the only name the crew sees. No email needed. Use letters, numbers and _ only.")
            }
        } else {
            field("Sailor name") {
                TextField("",text:$who).accessibilityLabel("Sailor name").textContentType(.username).autocorrectionDisabled().modifier(AuthInput())
                if mode == .login { hint("Signed up with an email before? You can type that email here instead.") }
            }
        }
    }
    @ViewBuilder private var passwordFields:some View {
        field(mode == .reset ? "New password" : "Password") {
            SecureField("",text:$password).accessibilityLabel(mode == .reset ? "New password" : "Password").textContentType(mode == .login ? .password : .newPassword).modifier(AuthInput())
        }
        if mode != .login {
            field("Retype password") {
                SecureField("",text:$confirm).accessibilityLabel("Retype password").textContentType(.newPassword).modifier(AuthInput())
                if !confirm.isEmpty { Text(confirm == password ? "The passwords match." : "The two passwords do not match. Please retype it.").font(EunoraTheme.body(11.5)).foregroundStyle(Color(hex:confirm == password ? 0x4A6A58 : 0x8A5A5A)) }
            }
        }
    }
    @ViewBuilder private var joinFields:some View {
        if mode == .join {
            field("Your birth month and year") {
                HStack(spacing:8) {
                    Menu {
                        Picker("Birth month",selection:$month) { Text("Month").tag(0);ForEach(1...12,id:\.self) { Text(Self.months[$0-1]).tag($0) } }
                    } label:{ birthSelection(month == 0 ? "Month" : Self.months[month-1]) }.accessibilityLabel("Birth month").accessibilityIdentifier("birth-month")
                    Menu {
                        Picker("Birth year",selection:$year) { Text("Year").tag(0);ForEach((Self.thisYear-79...Self.thisYear).reversed(),id:\.self) { Text(String($0)).tag($0) } }
                    } label:{ birthSelection(year == 0 ? "Year" : String(year)) }.accessibilityLabel("Birth year").accessibilityIdentifier("birth-year")
                }.pickerStyle(.menu).font(EunoraTheme.body(15)).tint(EunoraTheme.navy)
                hint("Eunora is for people aged 13 and older. We do not save your birth date.")
            }
            HStack(alignment:.top,spacing:10) {
                Button { agree.toggle() } label:{ Text(agree ? "✓" : "").font(EunoraTheme.body(13,weight:.bold)).frame(width:18,height:18).background(.white,in:RoundedRectangle(cornerRadius:3)).overlay(RoundedRectangle(cornerRadius:3).stroke(EunoraTheme.muted,lineWidth:1)).frame(width:28,height:28) }.contentShape(Rectangle().inset(by:-8)).accessibilityLabel("I am 13 or older. I agree to the Terms of use and the Privacy page.").accessibilityValue(agree ? "Checked" : "Not checked")
                Text(.init("I am 13 or older. I agree to the [Terms of use](eunora-info://terms) and the [Privacy page](eunora-info://privacy)."))
                    .font(EunoraTheme.body(13)).lineSpacing(3.9).padding(.vertical,1.95).foregroundStyle(Color(hex:0x4A6A7C)).tint(Color(hex:0x3A6A8C))
            }
        }
    }
    private func birthSelection(_ value:String)->some View {
        HStack(spacing:6) {
            Text(LocalizedStringKey(value)).lineLimit(1).minimumScaleFactor(0.85)
            Spacer(minLength:0)
            Text("⌄").accessibilityHidden(true)
        }.font(EunoraTheme.body(15)).frame(maxWidth:.infinity,minHeight:22.5,alignment:.leading)
            .padding(.horizontal,12).padding(.vertical,11)
            .background(.white.opacity(0.85),in:RoundedRectangle(cornerRadius:14))
            .overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.steel.opacity(0.28),lineWidth:1.5))
    }
    private var submitButton:some View {
        Button(account.busy ? "Setting sail…" : mode == .login ? "Log in" : mode == .join ? "Join the crew" : "Reset my password",action:submit)
            .font(EunoraTheme.body(15,weight:.bold)).tracking(0.6).foregroundStyle(.white).frame(maxWidth:.infinity,minHeight:51).background { WebPrimaryGradient().clipShape(Capsule()) }.padding(.top,4)
            .disabled(account.busy || (mode == .login && (who.trimmingCharacters(in:.whitespaces).isEmpty || password.isEmpty)))
            .accessibilityIdentifier("auth-submit")
    }
    private var helpLink:some View {
        Button("In crisis? Get help now") { onClose();onHelp?() }.font(EunoraTheme.body(12.5,weight:.bold)).foregroundStyle(Color(hex:0x8A5A2A)).padding(.top,8).frame(minHeight:18.75).contentShape(Rectangle().inset(by:-12.625))
    }
    private func field<V:View>(_ title:String,@ViewBuilder content:()->V)->some View {
        VStack(alignment:.leading,spacing:6) { Text(LocalizedStringKey(title)).textCase(.uppercase).font(EunoraTheme.body(12,weight:.bold)).tracking(0.72).foregroundStyle(Color(hex:0x5A7A82));content() }
    }
    private func hint(_ title:String)->some View { WebText(title,size:11.5,lineHeight:17.25,color:0x8A9AAA) }
    private func modeButton(_ title:String,_ value:Mode)->some View {
        Button { mode=value;error=nil } label:{ Text(LocalizedStringKey(title)).font(EunoraTheme.body(13,weight:.bold)).foregroundStyle(mode == value ? EunoraTheme.navy : EunoraTheme.muted).frame(maxWidth:.infinity).padding(.vertical,9).background(mode == value ? .white : .clear,in:Capsule()).shadow(color:mode == value ? EunoraTheme.navy.opacity(0.1) : .clear,radius:4,y:2) }.accessibilityIdentifier(value == .login ? "auth-login-tab" : "auth-signup-tab")
    }
    private func submit() {
        error=nil
        if mode == .join {
            guard name.range(of:"^[A-Za-z0-9_]{3,20}$",options:.regularExpression) != nil else { error="Use 3 to 20 letters, numbers or underscores for your sailor name.";return }
            guard month>0,year>0 else { error="Please choose your birth month and year.";return }
            guard !Self.isUnder13(year:year,month:month) else { blocked=true;return }
            guard agree else { error="Please tick the box to say you agree to the Terms of use and Privacy page.";return }
        }
        if mode != .login {
            guard password.count>=8 else { error="Your password needs at least 8 characters.";return }
            guard password==confirm else { error="The two passwords do not match. Please retype it.";return }
            // Production account/recovery writes remain gated until the complete recovery-code flow is verified.
            error="Please use the Eunora website to create or recover your account while this flow is being verified."
            return
        }
        Task { do { try await account.signIn(name:who,password:password);password="";onClose() } catch { self.error=error.localizedDescription } }
    }
    static func isUnder13(year:Int,month:Int,now:Date = .now)->Bool {
        var calendar=Calendar(identifier:.gregorian);calendar.timeZone = .current
        guard let boundary=calendar.date(from:DateComponents(year:year+13,month:month+1,day:1)) else { return true }
        return now < boundary
    }
    private static let months=["January","February","March","April","May","June","July","August","September","October","November","December"]
    private static var thisYear:Int { Calendar.current.component(.year,from:.now) }
    private static func suggestName()->String { ["CoralDrifter","TealHarbor","SeaSprite","SilverWave","MoonRipple","PearlTide","AquaLight","StormBreaker"].randomElement()!+String(Int.random(in:10...99)) }
}
private struct AuthInput:ViewModifier {
    func body(content:Content)->some View {
        content.font(EunoraTheme.body(14)).padding(.horizontal,16).padding(.vertical,12).frame(minHeight:48)
            .background(.white.opacity(0.8),in:RoundedRectangle(cornerRadius:14)).overlay(RoundedRectangle(cornerRadius:14).stroke(EunoraTheme.steel.opacity(0.28),lineWidth:1.5))
    }
}
