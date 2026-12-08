import SwiftUI

struct ScoreboardView: View {
    let match: Match
    let accent: Color

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(match.statusText)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            row(0, name: "You", color: accent)
            Divider()
            row(1, name: "Opponent", color: Theme.opponent)
        }
        .padding(18)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func row(_ p: Int, name: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Circle().fill(color).frame(width: 12, height: 12)
            Text(name)
                .font(.system(.headline, design: .rounded, weight: .semibold))
            Image(systemName: "tennisball.fill")
                .font(.caption)
                .foregroundStyle(color)
                .opacity(match.s.server == p && match.s.winner == nil ? 1 : 0)
            Spacer()
            ForEach(Array(match.s.sets.enumerated()), id: \.offset) { (_, set: [Int]) in
                Text("\(set[p])")
                    .font(.system(.title3, design: .rounded, weight: .medium))
                    .foregroundStyle(set[p] > set[1 - p] ? Color.primary : Color.secondary)
                    .frame(width: 24)
            }
            Text("\(match.s.games[p])")
                .font(.system(.title2, design: .rounded, weight: .bold))
                .frame(width: 30)
            Text(match.pointText(p))
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .frame(width: 56, height: 44)
                .background(color.opacity(0.22), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .contentTransition(.numericText())
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: match.pointText(p))
    }
}
