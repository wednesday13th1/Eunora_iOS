import Foundation
import Observation

@MainActor @Observable final class SailorDraft {
    var look=SailLook()
    var category="hats"
    var saving=false
    var status:String?
    private var owner:String?
    private var restored=false

    func updateAccount(_ profile:SailorProfile?) {
        guard !restored || profile?.id != owner else { return }
        restored=true
        owner=profile?.id
        look=profile?.sailor_look?.validated(using:WebCatalog.shared) ?? SailLook()
        status=nil
    }
}
@MainActor @Observable final class LighthouseDraft {
    var tab="help"
    var expanded:String?
    var activeResource:String?
    var answers:[Int:Int]=[:]
    var done=false
}

@MainActor @Observable final class CrewDraft {
    var rooms:[CrewRoom]=[]
    var selected:CrewRoom?
    var index=0
    var error:String?
    private var loaded=false
    private var loading=false
    func load(force:Bool=false) async {
        guard !loading,force || !loaded else { return }
        loading=true
        defer { loading=false }
        do {
            let data=try await EunoraService.shared.request("/rest/v1/rooms?select=id,name,description,emoji,room_members(count)&order=sort_order.asc",ttl:force ? 0 : 60)
            let result=try JSONDecoder().decode([CrewRoom].self,from:data)
            guard !Task.isCancelled else { return }
            rooms=result; index=min(index,max(0,rooms.count-1)); error=nil; loaded=true
        } catch { if !Task.isCancelled { self.error="Couldn't load the crews. Please try again." } }
    }
}
