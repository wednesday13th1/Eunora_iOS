import SwiftUI

private struct LighthouseData:Decodable {
    struct Info:Decodable,Identifiable { let id:String; let title:String; let source:String; let body:String; let points:[String] }
    struct Resource:Decodable { let name:String; let desc:String; let contact:String; let link:String }
    let info:[Info]
    let questions:[String]
    struct Helpline:Decodable { let name:String; let sub:String; let phone:String?; let text:String?; let desc:String }
    let helplines:[Helpline]
    let resources:[Resource]
    static let shared:LighthouseData = BundleData.load("lighthouse")
}
struct LighthouseView:View {
    @Bindable var draft:LighthouseDraft
    private let tabs=[("help","Get Help Now","SOS"),("learn","Learn","BookStack"),("quiz","Self-Check","Thought"),("resources","Resources","Flashlight"),("family","For family & friends","icon-blueHeart")]
    var body:some View {
        VStack(alignment:.leading,spacing:0) {
            VStack(alignment:.leading,spacing:0) {
                WebText("YOUR GUIDING LIGHT",size:12,lineHeight:18,color:0x8A7050,tracking:2.4).padding(.bottom,16)
                WebText(runs:[.init(text:"The Lighthouse",italic:true,color:0xC49A42)],size:28,lineHeight:33.6,serif:true,centered:false,heading:true).padding(.bottom,20)
                WebText("Learn about anorexia from trusted medical sources, check in with yourself through a gentle self-assessment, and find immediate help if you need it.",size:16,lineHeight:28.8,color:0x6A8A98).frame(maxWidth:440,alignment:.leading)
            }.padding(.bottom,48)
            HStack(alignment:.bottom,spacing:20) {
                WebArtwork(name:"lighthouse",width:80,height:160)
                WebText(runs:[.init(text:"\"A lighthouse does not chase ships. It stands steady, casting light so you can find your own way.\"",italic:true,color:0x7A8A7A)],size:14,lineHeight:23.1,serif:false,centered:false,heading:false).frame(maxWidth:180).padding(.bottom,24)
            }
            WebFlowLayout(gap:8) {
                ForEach(tabs,id:\.0) { id,label,asset in
                    Button { draft.tab=id } label: {
                        HStack(spacing:8) { Group { if id == "family" { Text("🫂").font(.system(size:16)) } else { WebArtwork(name:asset,width:24,height:18) } }; Text(label).font(EunoraTheme.body(14,weight:.bold));if id == "help" { Text("URGENT").font(EunoraTheme.body(10,weight:.bold)).foregroundStyle(.white).padding(.horizontal,7).padding(.vertical,1).background(Color(hex:0xC84040),in:Capsule()) } }
                            .padding(.horizontal,22).padding(.vertical,10).frame(minHeight:44)
                            .background(draft.tab == id ? EunoraTheme.steel.opacity(0.22) : .white.opacity(0.6),in:Capsule())
                            .overlay(Capsule().stroke(EunoraTheme.steel.opacity(draft.tab == id ? 1 : 0.25),lineWidth:1.5))
                    }.buttonStyle(.plain).accessibilityAddTraits(draft.tab == id ? .isSelected : [])
                }
            }
            .padding(.top,52).padding(.bottom,32)
            // Each panel retains its state; switching tabs does not fetch or reset draft.answers.
            if draft.tab == "help" { help }
            if draft.tab == "learn" { learn }
            if draft.tab == "quiz" { quiz }
            if draft.tab == "resources" { resources }
            if draft.tab == "family" { FamilyGuideView() }
        }.padding(.horizontal,EunoraTheme.pageInset).padding(.vertical,120).frame(maxWidth:.infinity)
            .background(LinearGradient(colors:[EunoraTheme.foam,EunoraTheme.sand,Color(hex:0xF8F3EE)],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.bottom) { OceanWaves(colors:[EunoraTheme.sand,EunoraTheme.sky,EunoraTheme.steel]).frame(height:100).allowsHitTesting(false) }
    }
    private var help:some View {
        VStack(alignment:.leading,spacing:16) {
            VStack(alignment:.leading,spacing:12) {
                WebArtwork(name:"Siren",width:54,height:40)
                Text("In a medical emergency, call 911 immediately").font(EunoraTheme.body(17,weight:.bold)).foregroundStyle(Color(hex:0xC84040))
                Text("If you or someone you know is in immediate physical danger, including medical complications from an eating disorder, do not wait. Call emergency services right away.").font(EunoraTheme.body(14)).lineSpacing(7)
                Link("Call 911",destination:URL(string:"tel:911")!).font(EunoraTheme.body(16,weight:.bold)).tracking(0.8).foregroundStyle(.white).padding(.horizontal,28).padding(.vertical,12).background(Color(hex:0xC84040),in:Capsule()).frame(minHeight:44)
            }.padding(20).frame(maxWidth:.infinity,alignment:.leading).background(Color(hex:0xC84040).opacity(0.08),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(Color(hex:0xC84040).opacity(0.3),lineWidth:2)).padding(.bottom,8)
            ForEach(LighthouseData.shared.helplines.indices,id:\.self) { index in
                let resource=LighthouseData.shared.helplines[index]
                let color=Color(hex:EunoraTheme.helplineColors[index])
                VStack(alignment:.leading,spacing:12) {
                    HStack(spacing:12) {
                        WebArtwork(name:["Phone","chatbubble","Floaty","seashell","starfish","coral"][index],width:26,height:26).frame(width:44,height:44).background(color.opacity(32.0/255),in:RoundedRectangle(cornerRadius:12))
                        VStack(alignment:.leading,spacing:4) { Text(resource.name).font(EunoraTheme.body(15,weight:.bold)); Text(LocalizedStringKey(resource.sub)).font(EunoraTheme.body(12)).foregroundStyle(EunoraTheme.deep) }
                    }
                    WebText(resource.desc,size:13,lineHeight:20.15,color:0x6A8A98).padding(.bottom,2)
                    if let phone=resource.phone,let url=URL(string:"tel:"+phone.filter(\.isNumber)) {
                        Link(phone,destination:url).font(EunoraTheme.body(13,weight:.bold)).padding(.horizontal,16).padding(.vertical,8).background(color.opacity(24.0/255),in:Capsule()).overlay(Capsule().stroke(color.opacity(53.0/255),lineWidth:1)).frame(minHeight:44)
                    }
                    if let text=resource.text { Text("Text: "+text).font(EunoraTheme.body(13)).padding(8).background(EunoraTheme.sand.opacity(0.2),in:Capsule()) }
                }.padding(.horizontal,24).padding(.vertical,22).frame(maxWidth:.infinity,alignment:.leading).background(.white.opacity(0.75),in:RoundedRectangle(cornerRadius:20)).overlay(RoundedRectangle(cornerRadius:20).stroke(color.opacity(48.0/255),lineWidth:1.5)).modifier(WebCardMotion(index:index))
            }
            Text("You deserve support right now. Not later, not when you are \"sick enough.\"").font(EunoraTheme.body(14,weight:.bold)).lineSpacing(7).multilineTextAlignment(.center)
        }
    }
    private var learn:some View {
        VStack(spacing:16) {
            Text("Information sourced from the Mayo Clinic, National Eating Disorders Association (NEDA), and the American Journal of Psychiatry. This is educational, not medical advice. The medical information on this tab is in English.").font(EunoraTheme.body(14)).lineSpacing(7).modifier(WebCard())
            ForEach(LighthouseData.shared.info) { info in
                Button { draft.expanded = draft.expanded == info.id ? nil : info.id } label: {
                    VStack(alignment:.leading,spacing:14) {
                        HStack { VStack(alignment:.leading,spacing:4) { Text(LocalizedStringKey(info.title)).font(EunoraTheme.body(15,weight:.bold)); Text("Source: "+info.source).font(EunoraTheme.body(11,weight:.bold)).foregroundStyle(EunoraTheme.deep) }; Spacer(); Text(draft.expanded == info.id ? "⌄" : "›") }
                        Text(LocalizedStringKey(info.body)).font(EunoraTheme.body(14)).lineSpacing(7).foregroundStyle(EunoraTheme.deep)
                        if draft.expanded == info.id { ForEach(info.points,id:\.self) { Text("• "+$0).font(EunoraTheme.body(14)).lineSpacing(6) } }
                    }.frame(maxWidth:.infinity,alignment:.leading).modifier(WebCard())
                }.buttonStyle(.plain)
            }
        }
    }
    private var resources:some View {
        VStack(spacing:12) {
            ForEach(LighthouseData.shared.resources.indices,id:\.self) { i in
                let resource=LighthouseData.shared.resources[i]
                VStack(alignment:.leading,spacing:12) {
                    Button { draft.activeResource = draft.activeResource == resource.name ? nil : resource.name } label: {
                        HStack { VStack(alignment:.leading,spacing:4) { Text(resource.name).font(EunoraTheme.body(15,weight:.bold)); Text(resource.desc).font(EunoraTheme.body(13)).lineSpacing(6).foregroundStyle(EunoraTheme.muted) }; Spacer(); Text("›") }
                    }.buttonStyle(.plain)
                    if draft.activeResource == resource.name {
                        Text(resource.contact).font(EunoraTheme.body(14))
                        Link("Visit resource →",destination:URL(string:resource.link)!).buttonStyle(WebButtonStyle(secondary:true))
                    }
                }.modifier(WebCard())
            }
        }
    }
    private var quiz:some View {
        VStack(alignment:.leading,spacing:24) {
            VStack(alignment:.leading,spacing:8) {
                Text("This is a self-reflection tool, not a medical diagnosis").font(EunoraTheme.body(14,weight:.bold))
                Text("This brief check-in is meant to help you notice patterns in your own experience. It cannot diagnose any condition. If you are concerned about your health, please reach out to a doctor, counselor, or one of the helplines on this page.").font(EunoraTheme.body(13)).lineSpacing(7)
            }.padding(.horizontal,24).padding(.vertical,18).background(EunoraTheme.gold.opacity(0.08),in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1.5)).padding(.bottom,8)
            if draft.done { result } else {
                ForEach(LighthouseData.shared.questions.indices,id:\.self) { index in
                    VStack(alignment:.leading,spacing:16) {
                        Text("\(index+1)/8  "+LighthouseData.shared.questions[index]).font(EunoraTheme.body(15,weight:.semibold)).lineSpacing(7)
                        LazyVGrid(columns:[GridItem(.adaptive(minimum:80),spacing:8)],spacing:8) {
                            ForEach(Array(["Not at all","A little","Sometimes","Often","Very much"].enumerated()),id:\.offset) { value,label in
                                Button(label) { draft.answers[index]=value }.font(EunoraTheme.body(12,weight:.semibold)).frame(maxWidth:.infinity,minHeight:44)
                                    .background(draft.answers[index] == value ? EunoraTheme.steel.opacity(0.22) : .white.opacity(0.7),in:RoundedRectangle(cornerRadius:12))
                                    .overlay(RoundedRectangle(cornerRadius:12).stroke(EunoraTheme.steel.opacity(draft.answers[index] == value ? 1 : 0.22),lineWidth:1.5))
                                    .accessibilityLabel("Question \(index+1): \(label)").accessibilityAddTraits(draft.answers[index] == value ? .isSelected : [])
                            }
                        }.buttonStyle(.plain)
                    }.padding(.horizontal,24).padding(.vertical,22).background(.white.opacity(0.72),in:RoundedRectangle(cornerRadius:18)).overlay(RoundedRectangle(cornerRadius:18).stroke(EunoraTheme.steel.opacity(0.2),lineWidth:1.5))
                }
                Text("\(draft.answers.count) of 8 answered").font(EunoraTheme.body(12))
                Button("See my results") { draft.done=true }.buttonStyle(WebButtonStyle()).disabled(draft.answers.count != 8)
            }
        }
    }
    private var result:some View {
        let score=draft.answers.values.reduce(0,+)
        let title=score <= 8 ? "Low Concern" : score <= 18 ? "Moderate Concern" : "High Concern"
        let message=score <= 8 ? "It looks like food and body image aren't causing you a lot of distress right now. Great job checking in with yourself, that self-awareness matters." : score <= 18 ? "Some of these patterns are worth paying attention to. You deserve support. It might really help to talk with a trusted adult, school counselor, or one of the helplines on this page." : "These patterns suggest you might benefit from professional support. Please know this is not a diagnosis, but reaching out to a trusted adult or calling a helpline today could make a real difference."
        return VStack(spacing:20) {
            Text("Your result").font(EunoraTheme.body(12,weight:.bold))
            Text(LocalizedStringKey(title)).font(EunoraTheme.display(40))
            Text(LocalizedStringKey(message)).font(EunoraTheme.body(15)).lineSpacing(8)
            Text("This check-in cannot diagnose any eating disorder or mental health condition. It is simply a way to notice patterns. Whatever your result, please speak with a healthcare professional if you have any concerns about your health.").font(EunoraTheme.body(13)).lineSpacing(7)
            Button("Retake quiz") { draft.answers=[:]; draft.done=false }.buttonStyle(WebButtonStyle(secondary:true))
            Button("See helplines & resources") { draft.tab="help" }.buttonStyle(WebButtonStyle())
        }.multilineTextAlignment(.center).modifier(WebCard())
    }
}
