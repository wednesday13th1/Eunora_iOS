import SwiftUI

struct FloatingLetterGallery:View {
    let letters:[WebLetter]
    let viewport:CGSize
    let onOpen:(WebLetter)->Void
    let onShelf:()->Void
    let onLogin:()->Void
    let total:Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset:CGFloat=0
    private var height:CGFloat { max(560,viewport.height) }
    private var shown:[WebLetter] { Array(letters.prefix(viewport.width < 640 ? 4 : 6)) }
    var body:some View {
        Group {
            if reduceMotion {
                VStack(spacing:36) {
                    heading
                    LazyVGrid(columns:[GridItem(.adaptive(minimum:140))],spacing:28) { ForEach(shown) { letter in BottleView(letter:letter) { onOpen(letter) } } }
                }.padding(.vertical,60)
            } else {
                ZStack(alignment:.top) {
                    ZStack {
                        ForEach(Array(shown.enumerated()),id:\.element.id) { index,letter in
                            let transform=placement(index)
                            BottleView(letter:letter) { onOpen(letter) }.frame(width:140)
                                .scaleEffect(transform.scale).rotationEffect(.degrees(transform.rotation))
                                .offset(x:transform.x,y:transform.y).opacity(transform.opacity)
                                .allowsHitTesting(transform.opacity > 0.9)
                                .accessibilityHidden(transform.opacity <= 0.9)
                        }
                        heading.frame(maxWidth:viewport.width < 640 ? 300 : 460).padding(.horizontal,8)
                    }.frame(maxWidth:.infinity).frame(height:height).clipped().offset(y:offset)
                }.frame(height:height*2.3,alignment:.top)
                    .onGeometryChange(for:CGFloat.self) { $0.frame(in:.named("voyage")).minY } action: { y in offset=min(max(-y,0),height*1.3) }
            }
        }
    }
    private var heading:some View {
        VStack(spacing:0) {
            WebText("MESSAGES FROM SURVIVORS",size:12,lineHeight:18,bold:true,color:0x4A6A82,tracking:2.4,centered:true).padding(.bottom,16)
            WebText(runs:[.init(text:"Letters in "),.init(text:"Bottles",italic:true,color:0x5A7A92)],size:30,lineHeight:36).padding(.bottom,18)
            if viewport.width > 640 {
                Text("Survivors have sealed their stories in these bottles. Click a bottle, watch the cork fly, and let the letter unfurl.").font(EunoraTheme.body(16)).lineSpacing(7).foregroundStyle(EunoraTheme.muted).padding(.bottom,18)
            }
            Button("Read all \(total) letters",action:onShelf).buttonStyle(WebButtonStyle(secondary:true)).accessibilityIdentifier("all-letters").padding(.bottom,10)
            Button(action:onLogin) { HStack(spacing:6) { WebArtwork(name:"icon-heartLetter",width:28,height:24); Text("Write your own letter") } }.buttonStyle(WebButtonStyle(secondary:true))
        }.multilineTextAlignment(.center)
    }
    private func placement(_ index:Int)->(x:CGFloat,y:CGFloat,scale:CGFloat,rotation:Double,opacity:Double) {
        let phone=viewport.width < 640
        let slots:[CGPoint] = phone ? [CGPoint(x:-0.6,y:-1),CGPoint(x:0.6,y:-1),CGPoint(x:-0.6,y:1),CGPoint(x:0.6,y:1)] : [CGPoint(x:-0.95,y:-0.75),CGPoint(x:0.95,y:-0.75),CGPoint(x:-1.05,y:0.55),CGPoint(x:1.05,y:0.55),CGPoint(x:-0.42,y:1.05),CGPoint(x:0.42,y:1.05)]
        let p=Double(offset/(height*1.3))
        let q0=min(1,max(0,(p-Double(index)*0.05)/0.5))
        let q=1-pow(1-q0,3)
        let slot=slots[index]
        let rx=phone ? viewport.width*0.27 : min(viewport.width*0.4,520)
        let ry=phone ? min(viewport.height*0.3,230) : min(viewport.height*0.3,250)
        let tx=Double(slot.x*rx),ty=Double(slot.y*ry)
        let angle=atan2(ty,tx)-(1-q)*1.9
        let radius=hypot(tx,ty)*(1+(1-q)*0.5)
        let scale=(phone ? 0.55 : viewport.width < 1000 ? 0.75 : 0.9)*(0.45+0.55*q)
        return(CGFloat(cos(angle)*radius),CGFloat(sin(angle)*radius),CGFloat(scale),(1-q) * -35,q)
    }
}
