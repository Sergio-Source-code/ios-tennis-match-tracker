import SwiftUI

struct CourtView: View {
    let match: Match
    let accent: Color

    var body: some View {
        GeometryReader { geo in
            let w: CGFloat = geo.size.width
            let h: CGFloat = geo.size.height
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.card)
                lines(w: w, h: h)
                player(0, w: w, h: h)
                player(1, w: w, h: h)
            }
        }
        .aspectRatio(2.0, contentMode: .fit)
    }

    private func lines(w: CGFloat, h: CGFloat) -> some View {
        let mx: CGFloat = w * 0.04
        let my: CGFloat = h * 0.08
        let cw: CGFloat = w - mx * 2
        let ch: CGFloat = h - my * 2
        let sy: CGFloat = ch * 0.125
        let sv: CGFloat = cw * 0.269
        let mid: CGFloat = w / 2
        return Path { (p: inout Path) in
            p.addRect(CGRect(x: mx, y: my, width: cw, height: ch))
            p.move(to: CGPoint(x: mx, y: my + sy))
            p.addLine(to: CGPoint(x: mx + cw, y: my + sy))
            p.move(to: CGPoint(x: mx, y: my + ch - sy))
            p.addLine(to: CGPoint(x: mx + cw, y: my + ch - sy))
            p.move(to: CGPoint(x: mid - sv, y: my + sy))
            p.addLine(to: CGPoint(x: mid - sv, y: my + ch - sy))
            p.move(to: CGPoint(x: mid + sv, y: my + sy))
            p.addLine(to: CGPoint(x: mid + sv, y: my + ch - sy))
            p.move(to: CGPoint(x: mid - sv, y: h / 2))
            p.addLine(to: CGPoint(x: mid + sv, y: h / 2))
        }
        .stroke(Color.primary.opacity(0.28), lineWidth: 1.5)
        .overlay(
            Path { (p: inout Path) in
                p.move(to: CGPoint(x: mid, y: my - 4))
                p.addLine(to: CGPoint(x: mid, y: my + ch + 4))
            }
            .stroke(Color.primary.opacity(0.6), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        )
    }

    private func player(_ p: Int, w: CGFloat, h: CGFloat) -> some View {
        let even: Bool = match.totalPoints % 2 == 0
        let serving: Bool = match.s.server == p
        let yFrac: CGFloat = p == 0 ? (even ? 0.62 : 0.38) : (even ? 0.38 : 0.62)
        let xFrac: CGFloat = p == 0 ? (serving ? 0.06 : 0.12) : (serving ? 0.94 : 0.88)
        let color: Color = p == 0 ? accent : Theme.opponent
        return ZStack {
            Circle().fill(color.opacity(0.25)).frame(width: 34, height: 34)
            Circle().fill(color).frame(width: 18, height: 18)
            if serving {
                Circle()
                    .fill(Color.primary.opacity(0.85))
                    .frame(width: 8, height: 8)
                    .offset(x: p == 0 ? 20 : -20, y: -10)
            }
        }
        .position(x: w * xFrac, y: h * yFrac)
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: match.totalPoints)
        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: match.s.server)
    }
}
