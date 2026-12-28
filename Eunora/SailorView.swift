import SwiftUI

struct SailorView: View {
    let account: AccountStore
    let onLogin: () -> Void
    @Bindable var draft:SailorDraft
    private let categories = [("hats","Hat","hat"),("jackets","Jacket","jacket"),("accessories","Accessory","accessory"),("auras","Aura","aura"),("companions","Companion","companion")]
    private var xp: Int { account.profile?.total_xp ?? 0 }
    private var activeKey: String { categories.first { $0.0 == draft.category }!.2 }

    var body: some View {
        VStack(spacing:32) {
            SectionHeading(eyebrow:"Your Sailor & Ship",title:"Customize Your",emphasis:"Journey",detail:"Unlock rewards, decorate your cabin, and collect companions as you progress. Everything is safe and cozy!")
            Button(draft.saving ? "Saving…" : "Save my sailor and cabin") {
                guard account.signedIn else { onLogin(); return }
                guard !draft.saving else { return }
                draft.saving = true
                let snapshot = draft.look
                Task {
                    defer { draft.saving = false }
                    do { try await account.saveLook(snapshot); draft.status = "Saved" }
                    catch { draft.status = error.localizedDescription }
                }
            }.buttonStyle(WebButtonStyle()).disabled(draft.saving)
            Text(draft.status ?? (account.signedIn ? "" : "Create a free account to save your look.")).font(EunoraTheme.body(13)).foregroundStyle(EunoraTheme.muted)
            VStack(alignment:.leading,spacing:20) {
                HStack { Text("Sailor Avatar").font(EunoraTheme.body(16,weight:.bold)); Spacer(); Text("Edit").font(EunoraTheme.body(11)) }
                AvatarPreview(look:draft.look).frame(width:174,height:216).background(EunoraTheme.foam.opacity(0.4),in:RoundedRectangle(cornerRadius:16)).frame(maxWidth:.infinity)
                LazyVGrid(columns:[GridItem(.adaptive(minimum:80),spacing:6)],spacing:6) {
                    ForEach(categories,id:\.0) { id,title,_ in
                        Button(title) { draft.category = id }.font(EunoraTheme.body(12,weight:.bold))
                            .frame(maxWidth:.infinity,minHeight:44)
                            .background(draft.category == id ? EunoraTheme.steel.opacity(0.18) : .clear,in:Capsule())
                            .overlay(Capsule().stroke(draft.category == id ? EunoraTheme.deep.opacity(0.5) : EunoraTheme.steel.opacity(0.25),lineWidth:1.5))
                            .accessibilityAddTraits(draft.category == id ? .isSelected : [])
                    }
                }
                LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:8) {
                    ForEach(WebCatalog.shared.avatar[draft.category] ?? []) { item in
                        Button {
                            guard item.cost <= xp else { return }
                            draft.look.avatar[activeKey] = item.id
                            draft.status = nil
                        } label: {
                            HStack(spacing:8) {
                                Text("✦")
                                VStack(alignment:.leading,spacing:4) {
                                    Text(LocalizedStringKey(item.label)).font(EunoraTheme.body(12,weight:.bold))
                                    if draft.look.avatar[activeKey] == item.id { Text("Equipped").font(EunoraTheme.body(10)) }
                                    else if item.cost > xp { HStack(spacing:3) { WebArtwork(name:"Lock",width:12,height:12); Text("\(item.cost)"); WebArtwork(name:"AnchorImage",width:12,height:12) }.font(EunoraTheme.body(10)).foregroundStyle(EunoraTheme.gold) }
                                }
                            }.frame(maxWidth:.infinity,minHeight:52).padding(4)
                                .background(draft.look.avatar[activeKey] == item.id ? EunoraTheme.steel.opacity(0.18) : .white.opacity(0.5),in:RoundedRectangle(cornerRadius:12))
                                .overlay(RoundedRectangle(cornerRadius:12).stroke(draft.look.avatar[activeKey] == item.id ? EunoraTheme.deep.opacity(0.5) : EunoraTheme.steel.opacity(0.2),lineWidth:1.5))
                        }.buttonStyle(.plain).accessibilityLabel(item.label).accessibilityValue(draft.look.avatar[activeKey] == item.id ? "Equipped" : item.cost > xp ? "Locked, \(item.cost) Gold Anchors" : "Available")
                    }
                }
            }.modifier(WebCard()).modifier(WebCardMotion())
            inventory
            VStack(alignment:.leading,spacing:20) {
                HStack { Text("Boat Cabin Interior").font(EunoraTheme.body(16,weight:.bold)); Spacer(); Text("Decorate").font(EunoraTheme.body(11)) }
                CabinPreview(placed:draft.look.placed).aspectRatio(460/200,contentMode:.fit).clipShape(RoundedRectangle(cornerRadius:12))
                LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:8) {
                    ForEach(WebCatalog.shared.decor) { item in
                        Button {
                            guard item.cost <= xp else { return }
                            if draft.look.placed.contains(item.id) { draft.look.placed.removeAll { $0 == item.id } } else { draft.look.placed.append(item.id) }
                            draft.status = nil
                        } label: {
                            VStack(spacing:6) {
                                WebArtwork(name:decorAsset(item.id),width:40,height:30)
                                Text(LocalizedStringKey(item.label)).font(EunoraTheme.body(12,weight:.bold))
                                Text(draft.look.placed.contains(item.id) ? "Placed ✓" : item.cost > xp ? "\(item.cost) Gold Anchors" : "Place")
                                    .font(EunoraTheme.body(10)).foregroundStyle(EunoraTheme.muted)
                            }.frame(maxWidth:.infinity,minHeight:90)
                                .background(draft.look.placed.contains(item.id) ? EunoraTheme.steel.opacity(0.18) : .white.opacity(0.5),in:RoundedRectangle(cornerRadius:12))
                        }.buttonStyle(.plain).accessibilityLabel(item.label).accessibilityValue(draft.look.placed.contains(item.id) ? "Placed" : "Not placed")
                    }
                }
            }.modifier(WebCard()).modifier(WebCardMotion())
        }.buttonStyle(.plain).padding(.horizontal,EunoraTheme.pageInset).padding(.top,EunoraTheme.sectionTop).padding(.bottom,EunoraTheme.sectionBottom).frame(maxWidth:.infinity)
            .background(LinearGradient(colors:[Color(hex:0xF8F3EE),Color(hex:0xF2EDE8),Color(hex:0xEDE8E2)],startPoint:.top,endPoint:.bottom))
            .onChange(of: account.profile?.id,initial:true) { _,_ in draft.updateAccount(account.profile) }
    }
    private var inventory: some View {
        VStack(alignment:.leading,spacing:18) {
            Text("Rewards & Inventory").font(EunoraTheme.body(16,weight:.bold))
            HStack(alignment:.top) {
                VStack(alignment:.leading,spacing:8) { Text("Currency").font(EunoraTheme.body(11)); Text("\(xp)").font(EunoraTheme.body(22,weight:.bold)); Text("Gold Anchors").font(EunoraTheme.body(11)) }.frame(maxWidth:.infinity,alignment:.leading)
                VStack(alignment:.leading,spacing:8) { Text("Level").font(EunoraTheme.body(11)); WebArtwork(name:xp < 1000 ? "Bucket" : xp < 2200 ? "Compass" : "Hat",width:40,height:40); Text(xp < 1000 ? "Deckhand" : xp < 2200 ? "First Mate" : xp < 4000 ? "Navigator" : "Captain").font(EunoraTheme.body(11)) }.frame(maxWidth:.infinity,alignment:.leading)
            }.padding(16).background(EunoraTheme.sand.opacity(0.2),in:RoundedRectangle(cornerRadius:12))
            Text("Complete quests to earn Gold Anchors and unlock items!").font(EunoraTheme.body(13)).lineSpacing(6).foregroundStyle(EunoraTheme.muted)
            if let next = WebCatalog.shared.decor.filter({ $0.cost > xp }).min(by: { $0.cost < $1.cost }) {
                Text("Next Reward").font(EunoraTheme.body(12,weight:.bold))
                Text("Earn \(next.cost - xp) more Gold Anchors to unlock \"\(next.label)\"").font(EunoraTheme.body(13)).lineSpacing(6)
            }
        }.modifier(WebCard())
    }
    private func decorAsset(_ id:String)->String { ["couch":"Couch","shelf":"BookStack","teaset":"Tea","lights":"Lights","map":"Map","plant":"Plant","lantern":"Lantern"][id] ?? "Anchor" }
}

struct AvatarPreview: View {
    let look:SailLook
    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let aura = look.avatar["aura"], aura != "none" { layer("avatar-aura-"+aura,geo) }
                layer("avatar-jacket-"+(look.avatar["jacket"] ?? "stripes"),geo)
                layer("avatar-head",geo)
                layer("avatar-hat-"+(look.avatar["hat"] ?? "sailor"),geo)
                if let item=look.avatar["accessory"],item != "none" { layer("avatar-accessory-"+item,geo) }
                if let item=look.avatar["companion"],item != "none" { layer("avatar-companion-"+item,geo) }
            }
        }.aspectRatio(160/195,contentMode:.fit).accessibilityElement(children:.ignore).accessibilityLabel("Sailor preview").accessibilityValue(look.avatar.values.sorted().joined(separator:", "))
    }
    private func layer(_ name:String,_ geo:GeometryProxy)->some View { WebArtwork(name:name,width:geo.size.width,height:geo.size.height) }
}
struct CabinPreview: View {
    let placed:[String]
    private let order = ["base","floor","porthole","lights","map","shelf","couch","teaset","plant","lantern"]
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(order.filter { ["base","floor","porthole"].contains($0) || placed.contains($0) },id:\.self) { id in
                    WebArtwork(name:"cabin-"+id,width:geo.size.width,height:geo.size.height)
                }
            }
        }.accessibilityElement(children:.ignore).accessibilityLabel("Boat Cabin Interior").accessibilityValue(placed.joined(separator:", "))
    }
}
