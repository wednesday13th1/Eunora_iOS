import SwiftUI

struct SailorView: View {
    let account: AccountStore
    let onLogin: () -> Void
    @Bindable var draft:SailorDraft
    private let categories = [("hats","Hat","hat"),("jackets","Jacket","jacket"),("accessories","Accessory","accessory"),("auras","Aura","aura"),("companions","Companion","companion")]
    private var xp: Int { account.profile?.total_xp ?? 0 }
    private var activeKey: String { categories.first { $0.0 == draft.category }!.2 }

    var body: some View {
        VStack(spacing:0) {
            SectionHeading(eyebrow:"Your Sailor & Ship",title:"Customize Your",emphasis:"Journey",detail:"Unlock rewards, decorate your cabin, and collect companions as you progress. Everything is safe and cozy!",eyebrowColor:0xC49A42,emphasisColor:0x2C4A5C,headingSize:28).padding(.bottom,52)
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
            }.buttonStyle(WebButtonStyle()).disabled(draft.saving).padding(.bottom,14)
            Text(draft.status ?? (account.signedIn ? "" : "Create a free account to save your look.")).font(EunoraTheme.body(13)).foregroundStyle(EunoraTheme.muted).padding(.bottom,22)
            VStack(alignment:.leading,spacing:20) {
                HStack { Text("Sailor Avatar").font(EunoraTheme.body(16,weight:.bold)); Spacer(); Text("Edit").font(EunoraTheme.body(12,weight:.bold)).foregroundStyle(Color(hex:0x8A6020)).padding(.horizontal,14).padding(.vertical,5).background(EunoraTheme.gold.opacity(0.15),in:Capsule()).overlay(Capsule().stroke(EunoraTheme.gold.opacity(0.3),lineWidth:1)) }
                AvatarPreview(look:draft.look).frame(width:160,height:195).padding(.horizontal,8).padding(.vertical,16).background(LinearGradient(colors:[EunoraTheme.sky.opacity(0.25),EunoraTheme.sand.opacity(0.3)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:16)).frame(maxWidth:.infinity)
                WebFlowLayout(gap:6) {
                    ForEach(categories,id:\.0) { id,title,_ in
                        Button(title) { draft.category=id }.font(EunoraTheme.body(13,weight:.bold)).padding(.horizontal,17.5)
                            .frame(minHeight:44.5)
                            .background(draft.category == id ? EunoraTheme.steel.opacity(0.18) : .clear,in:Capsule())
                            .overlay(Capsule().stroke(draft.category == id ? EunoraTheme.steel : EunoraTheme.steel.opacity(0.25),lineWidth:1.5))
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
                            HStack(spacing:10) {
                                Text("✦").frame(width:20)
                                VStack(alignment:.leading,spacing:4) {
                                    Text(LocalizedStringKey(item.label)).font(EunoraTheme.body(13,weight:.bold)).lineLimit(1).truncationMode(.tail)
                                    if draft.look.avatar[activeKey] == item.id { Text("Equipped").font(EunoraTheme.body(10)) }
                                    else if item.cost > xp { HStack(spacing:3) { WebArtwork(name:"Lock",width:12,height:12); Text("\(item.cost)"); WebArtwork(name:"AnchorImage",width:12,height:12) }.font(EunoraTheme.body(10)).foregroundStyle(EunoraTheme.gold) }
                                }
                            }.frame(maxWidth:.infinity,minHeight:36).padding(.horizontal,12).padding(.vertical,10)
                                .background(draft.look.avatar[activeKey] == item.id ? EunoraTheme.steel.opacity(0.18) : item.cost <= xp ? .white.opacity(0.7) : Color(hex:0xF0EBE6).opacity(0.5),in:RoundedRectangle(cornerRadius:12))
                                .overlay(RoundedRectangle(cornerRadius:12).stroke(draft.look.avatar[activeKey] == item.id ? EunoraTheme.steel : EunoraTheme.steel.opacity(item.cost <= xp ? 0.2 : 0.12),lineWidth:1.5))
                        }.opacity(item.cost <= xp ? 1 : 0.7).buttonStyle(.plain).accessibilityLabel(item.label).accessibilityValue(draft.look.avatar[activeKey] == item.id ? "Equipped" : item.cost > xp ? "Locked, \(item.cost) Gold Anchors" : "Available")
                    }
                }
            }.modifier(WebCard()).modifier(WebCardMotion()).padding(.bottom,20)
            inventory.padding(.bottom,20)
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
                            HStack(spacing:10) {
                                WebArtwork(name:decorAsset(item.id),width:40,height:30)
                                VStack(alignment:.leading,spacing:2) {
                                    Text(LocalizedStringKey(item.label)).font(EunoraTheme.body(13,weight:.bold))
                                    if item.cost > xp { HStack(spacing:4) { WebArtwork(name:"Lock",width:16,height:16);Text("\(item.cost)");WebArtwork(name:"AnchorImage",width:16,height:16) }.font(EunoraTheme.body(10,weight:.semibold)).foregroundStyle(EunoraTheme.gold) }
                                    else if draft.look.placed.contains(item.id) { Text("Placed ✓").font(EunoraTheme.body(10,weight:.semibold)).foregroundStyle(Color(hex:0x7A9AB0)) }
                                }.frame(maxWidth:.infinity,alignment:.leading)
                            }.padding(.horizontal,14).padding(.vertical,10).frame(maxWidth:.infinity,minHeight:54)
                                .background(draft.look.placed.contains(item.id) ? EunoraTheme.steel.opacity(0.15) : item.cost <= xp ? .white.opacity(0.8) : Color(hex:0xF0EBE6).opacity(0.6),in:RoundedRectangle(cornerRadius:12))
                                .overlay(RoundedRectangle(cornerRadius:12).stroke(draft.look.placed.contains(item.id) ? EunoraTheme.steel : EunoraTheme.steel.opacity(item.cost <= xp ? 0.2 : 0.12),lineWidth:1.5)).opacity(item.cost <= xp ? 1 : 0.65)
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
            HStack(alignment:.top,spacing:10) {
                VStack(alignment:.leading,spacing:0) { Text("Currency").font(EunoraTheme.body(11)).padding(.bottom,4); Text("\(xp)").font(EunoraTheme.body(22,weight:.bold)); Text("Gold Anchors").font(EunoraTheme.body(11)) }.padding(.horizontal,14).padding(.vertical,12).frame(maxWidth:.infinity,alignment:.leading).background(Color(hex:0xF8F3EE).opacity(0.8),in:RoundedRectangle(cornerRadius:12))
                VStack(alignment:.leading,spacing:0) { Text("Level").font(EunoraTheme.body(11)).padding(.bottom,4); WebArtwork(name:EunoraTheme.rank(xp).asset,width:40,height:22); Text(LocalizedStringKey(EunoraTheme.rank(xp).name)).font(EunoraTheme.body(11)) }.padding(.horizontal,14).padding(.vertical,12).frame(maxWidth:.infinity,alignment:.leading).background(Color(hex:0xF8F3EE).opacity(0.8),in:RoundedRectangle(cornerRadius:12))
            }
            Text("Complete quests to earn Gold Anchors and unlock items!").font(EunoraTheme.body(13)).lineSpacing(6).foregroundStyle(EunoraTheme.muted)
            if let next = NextReward.all.first(where:{$0.cost > xp}) {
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
