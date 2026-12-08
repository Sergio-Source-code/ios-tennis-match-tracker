import SwiftUI

struct ContentView: View {
    @State private var match = Match()
    @AppStorage("myColor") private var colorRaw: String = PlayerColor.yellow.rawValue

    private var playerColor: PlayerColor {
        PlayerColor(rawValue: colorRaw) ?? .yellow
    }

    var body: some View {
        ZStack {
            Theme.background(playerColor.color).ignoresSafeArea()
            VStack(spacing: 18) {
                header
                ScoreboardView(match: match, accent: playerColor.color)
                CourtView(match: match, accent: playerColor.color)
                Spacer(minLength: 0)
                if match.s.winner != nil {
                    winnerBanner
                }
                pointButtons
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: match.s.winner)
        .sensoryFeedback(.impact, trigger: match.pointCount)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Text("Match")
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Spacer()
            colorPicker
            Button {
                match.undo()
            } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(Theme.card, in: Circle())
            }
            .disabled(!match.canUndo)
            .opacity(match.canUndo ? 1 : 0.4)
            menu
        }
        .foregroundStyle(.primary)
    }

    private var colorPicker: some View {
        HStack(spacing: 6) {
            ForEach(PlayerColor.allCases) { (c: PlayerColor) in
                Button {
                    colorRaw = c.rawValue
                } label: {
                    Circle()
                        .fill(c.color)
                        .frame(width: 22, height: 22)
                        .overlay(
                            Circle().stroke(Color.primary, lineWidth: playerColor == c ? 2.5 : 0).padding(-4)
                        )
                        .frame(width: 34, height: 44)
                }
                .accessibilityLabel(c.title)
            }
        }
        .padding(.horizontal, 6)
        .background(Theme.card, in: Capsule())
    }

    private var menu: some View {
        Menu {
            Button("New match, I serve") { match.reset(server: 0) }
            Button("New match, opponent serves") { match.reset(server: 1) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 44, height: 44)
                .background(Theme.card, in: Circle())
        }
    }

    private var winnerBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "trophy.fill")
                .foregroundStyle(match.s.winner == 0 ? playerColor.color : Theme.opponent)
            Text(match.statusText)
                .font(.system(.headline, design: .rounded, weight: .bold))
            Spacer()
            Button("Rematch") {
                match.reset(server: 0)
            }
            .font(.system(.subheadline, design: .rounded, weight: .semibold))
            .frame(minHeight: 44)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var pointButtons: some View {
        HStack(spacing: 12) {
            pointButton(title: "You", p: 0, bg: playerColor.color, fg: playerColor.onColor)
            pointButton(title: "Opponent", p: 1, bg: Theme.opponent, fg: Color.white)
        }
    }

    private func pointButton(title: String, p: Int, bg: Color, fg: Color) -> some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                match.point(for: p)
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                Text(title)
                    .font(.system(.headline, design: .rounded, weight: .bold))
            }
            .foregroundStyle(fg)
            .frame(maxWidth: .infinity, minHeight: 96)
            .background(bg, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .disabled(match.s.winner != nil)
        .opacity(match.s.winner != nil ? 0.4 : 1)
    }
}
