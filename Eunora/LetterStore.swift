import Foundation
import Observation

@MainActor @Observable final class LetterStore {
    private(set) var letters=WebLetter.bundled
    private(set) var featured=Array(WebLetter.bundled.shuffled())
    private(set) var hearts:[String:Int]=[:]
    private(set) var revision=0
    private var loaded=false
    private var loading=false

    func load() async {
        guard !loaded,!loading else { return }
        loading=true
        defer { loading=false }
        struct Row:Decodable {
            struct Author:Decodable { let sailor_name:String? }
            let id:Int; let body:String; let translations:[String:String]?; let profiles:Author?
        }
        do {
            let data=try await EunoraService.shared.request("/rest/v1/letters?select=id,body,translations,profiles(sailor_name)&status=eq.approved&order=created_at.desc&limit=300")
            let rows=try JSONDecoder().decode([Row].self,from:data)
            guard !Task.isCancelled else { return }
            let colors=["#4e7d70","#3d6878","#4a6875","#7d6040","#3d6880","#4a5878"]
            let community=rows.enumerated().map { index,row in
                let first=row.body.components(separatedBy:CharacterSet(charactersIn:".!?\n")).first?.trimmingCharacters(in:.whitespaces) ?? ""
                return WebLetter(id:1000+row.id,name:row.profiles?.sailor_name ?? "A sailor",preview:String(first.prefix(48))+"…",glassColor:colors[index%6],text:row.body,translations:row.translations,floatDelay:Double(index%6)*0.3)
            }
            letters=WebLetter.bundled+community
            featured=Array(community.prefix(2))+(WebLetter.bundled+Array(community.dropFirst(2))).shuffled()
            loaded=true; revision += 1
        } catch { /* Bundled letters stay available offline. */ }
        guard !Task.isCancelled else { return }
        struct HeartRow:Decodable { let letter_key:String; let hearts:Int }
        if let data=try? await EunoraService.shared.request("/rest/v1/rpc/letter_heart_counts",method:"POST",body:Data("{}".utf8)),let rows=try? JSONDecoder().decode([HeartRow].self,from:data),!Task.isCancelled {
            hearts=Dictionary(rows.map { ($0.letter_key,$0.hearts) },uniquingKeysWith:max)
        }
    }
    static func key(_ id:Int)->String { id >= 1000 ? "u\(id-1000)" : "s\(id)" }
}
