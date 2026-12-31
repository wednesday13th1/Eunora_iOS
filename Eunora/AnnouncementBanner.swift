import SwiftUI

struct PublicAnnouncement:Decodable,Identifiable { let id:Int;let message:String;let kind:String }
struct AnnouncementBanner:View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var announcement:PublicAnnouncement?
    @State private var dismissed:Int?
    var body:some View {
        Group {
            if let a=announcement,a.id != dismissed {
                let warning=a.kind == "warn"
                HStack(spacing:12) {
                    Text(a.message).font(EunoraTheme.body(14)).lineSpacing(7).frame(maxWidth:.infinity,alignment:.leading)
                    Button { dismissed=a.id } label:{Text("✕").font(.system(size:13)).frame(width:28,height:28).background(EunoraTheme.navy.opacity(0.1),in:Circle()).frame(width:44,height:44)}.accessibilityLabel("Close announcement")
                }.foregroundStyle(Color(hex:warning ? 0x6A4A10 : 0x2C4A5C)).padding(.leading,18).padding(.trailing,7).padding(.vertical,12)
                    .background(Color(hex:warning ? 0xFAF0D6 : 0xECF4FA).opacity(0.96),in:RoundedRectangle(cornerRadius:18))
                    .overlay(RoundedRectangle(cornerRadius:18).stroke(warning ? EunoraTheme.gold.opacity(0.55) : EunoraTheme.steel.opacity(0.6),lineWidth:1.5))
                    .shadow(color:EunoraTheme.navy.opacity(0.22),radius:17,y:12).frame(maxWidth:560).padding(.horizontal,12).padding(.bottom,16)
            }
        }.task(id:scenePhase) {
            guard scenePhase == .active else { return }
            repeat {
                if let data=try? await EunoraService.shared.request("/rest/v1/announcements?select=id,message,kind&order=created_at.desc&limit=1",ttl:120),let rows=try? JSONDecoder().decode([PublicAnnouncement].self,from:data),!Task.isCancelled { announcement=rows.first }
                do { try await Task.sleep(for:.seconds(120)) } catch { return }
            } while !Task.isCancelled
        }
    }
}
