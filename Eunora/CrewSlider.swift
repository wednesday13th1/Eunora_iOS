import SwiftUI

struct CrewSlider:View {
    @Bindable var draft:CrewDraft
    let viewportWidth:CGFloat
    let onLogin:()->Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var width:CGFloat { viewportWidth < 640 ? min(270,viewportWidth*0.7) : 320 }
    private var gap:CGFloat { viewportWidth < 640 ? 14 : 22 }
    var body:some View {
        VStack(spacing:8) {
            GeometryReader { geometry in
                Color.clear.frame(width:geometry.size.width,height:310)
                    .overlay(alignment:.leading) {
                        HStack(alignment:.center,spacing:gap) {
                            ForEach(Array(draft.rooms.enumerated()),id:\.element.id) { index,room in card(room,index:index) }
                        }.fixedSize(horizontal:true,vertical:false)
                            .offset(x:geometry.size.width/2-(CGFloat(draft.index)*(width+gap)+width/2))
                            .frame(width:geometry.size.width,alignment:.leading)
                            .animation(reduceMotion ? nil : .timingCurve(0.65,0,0.2,1,duration:0.75),value:draft.index)
                    }
                    .overlay {
                        HStack { if draft.index > 0 { arrow(-1) };Spacer();if draft.index < draft.rooms.count-1 { arrow(1) } }
                    }.contentShape(Rectangle()).clipped()
                    .simultaneousGesture(DragGesture(minimumDistance:8).onEnded { value in
                        guard abs(value.translation.width) > 40,abs(value.translation.width) > abs(value.translation.height) else { return }
                        move(value.translation.width < 0 ? 1 : -1)
                    })
            }.frame(height:310)
            Text("\(draft.index+1) / \(draft.rooms.count)").font(EunoraTheme.body(12.5,weight:.bold)).foregroundStyle(EunoraTheme.muted).accessibilityIdentifier("crew-page")
        }.accessibilityElement(children:.contain).accessibilityLabel("Find your crew")
    }
    private func card(_ room:CrewRoom,index:Int)->some View {
        let distance=abs(index-draft.index)
        let active=distance == 0
        return VStack(alignment:.leading,spacing:0) {
            HStack(spacing:12) {
                WebArtwork(name:CrewArtwork.asset(room.emoji),width:active ? 39 : 30,height:active ? 39 : 30)
                Text(LocalizedStringKey(room.name)).font(EunoraTheme.body(active ? 19 : 15,weight:.bold))
            }
            WebText(room.description,size:active ? 14 : 12.5,lineHeight:(active ? 14 : 12.5)*1.65,color:0x6A8A98).frame(maxHeight:.infinity,alignment:.top).clipped().padding(.top,14).padding(.bottom,8)
            HStack {
                Text("\(room.members) sailors").font(EunoraTheme.body(12,weight:.bold)).foregroundStyle(Color(hex:0x8AA4B0))
                Spacer(minLength:4)
                if active { Button("Join",action:onLogin).font(EunoraTheme.body(12,weight:.bold)).foregroundStyle(.white).frame(height:18).padding(.horizontal,17).padding(.vertical,8).background{WebPrimaryGradient().clipShape(Capsule())}.contentShape(Rectangle().inset(by:-5)).buttonStyle(.plain).transition(.offset(y:16).combined(with:.opacity)) }
            }.frame(minHeight:34)
        }.padding(24).frame(width:width,height:active ? 270 : distance == 1 ? 225 : 190)
            .background(.white.opacity(active ? 0.88 : 0.6),in:RoundedRectangle(cornerRadius:24))
            .opacity(active ? 1 : distance == 1 ? 0.8 : 0.5)
            .shadow(color:EunoraTheme.navy.opacity(active ? 0.16 : 0.06),radius:active ? 22 : 7,y:active ? 18 : 4)
            .contentShape(Rectangle()).onTapGesture { if active { draft.selected=room } else { draft.index=index } }
            .accessibilityElement(children:.contain).accessibilityLabel(room.name).accessibilityAddTraits(active ? .isSelected : [])
    }
    private func arrow(_ direction:Int)->some View {
        Button { move(direction) } label: { Text(direction < 0 ? "‹" : "›").font(.system(size:20)).frame(width:44,height:44).background(.white.opacity(0.8),in:Circle()).overlay(Circle().stroke(EunoraTheme.steel.opacity(0.5),lineWidth:1.5)) }
            .shadow(color:EunoraTheme.navy.opacity(0.15),radius:9,y:6).buttonStyle(.plain).accessibilityLabel(direction < 0 ? "Previous letters" : "Next letters")
    }
    private func move(_ direction:Int) { draft.index=min(max(0,draft.index+direction),max(0,draft.rooms.count-1)) }
}
