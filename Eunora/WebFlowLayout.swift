import SwiftUI

/// CSS flex-wrap for source-sized category pills; no equal-width grid columns.
struct WebFlowLayout:Layout {
    var gap:CGFloat=6
    var centered=false
    func sizeThatFits(proposal:ProposedViewSize,subviews:Subviews,cache:inout())->CGSize {
        let width=proposal.width ?? 320
        return CGSize(width:width,height:positions(width:width,subviews:subviews).height)
    }
    func placeSubviews(in bounds:CGRect,proposal:ProposedViewSize,subviews:Subviews,cache:inout()) {
        let layout=positions(width:bounds.width,subviews:subviews)
        for (index,point) in layout.points.enumerated() { subviews[index].place(at:CGPoint(x:bounds.minX+point.x,y:bounds.minY+point.y),anchor:.topLeading,proposal:.unspecified) }
    }
    private func positions(width:CGFloat,subviews:Subviews)->(points:[CGPoint],height:CGFloat) {
        var x:CGFloat=0,y:CGFloat=0,row:CGFloat=0,points:[CGPoint]=[]
        for view in subviews {
            let size=view.sizeThatFits(.unspecified)
            if x>0 && x+size.width>width {x=0;y += row+gap;row=0}
            points.append(CGPoint(x:x,y:y));x += size.width+gap;row=max(row,size.height)
        }
        if centered {
            for rowY in Set(points.map(\.y)) {
                let indices=points.indices.filter{points[$0].y == rowY}
                let end=indices.map{points[$0].x+subviews[$0].sizeThatFits(.unspecified).width}.max() ?? 0
                for i in indices { points[i].x += max(0,(width-end)/2) }
            }
        }
        return (points,y+row)
    }
}
