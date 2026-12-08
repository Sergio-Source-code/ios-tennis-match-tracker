import SwiftUI
import Observation

// Index 0 = you, index 1 = opponent.
struct Snapshot {
    var points: [Int] = [0, 0]
    var games: [Int] = [0, 0]
    var sets: [[Int]] = []
    var inTiebreak: Bool = false
    var tbStart: Int = 0
    var server: Int = 0
    var winner: Int? = nil
}

@Observable
final class Match {
    var s = Snapshot()
    var undoStack: [Snapshot] = []
    var pointCount: Int = 0

    var canUndo: Bool { !undoStack.isEmpty }

    var totalPoints: Int { s.points[0] + s.points[1] }

    func point(for p: Int) {
        guard s.winner == nil else { return }
        undoStack.append(s)
        pointCount += 1
        let o = 1 - p
        s.points[p] += 1
        let a = s.points[p]
        let b = s.points[o]
        if s.inTiebreak {
            if a >= 7 && a - b >= 2 {
                winGame(p)
            } else {
                s.server = tiebreakServer()
            }
        } else if a >= 4 && a - b >= 2 {
            winGame(p)
        }
    }

    private func tiebreakServer() -> Int {
        let t = s.points[0] + s.points[1]
        return ((t + 1) / 2) % 2 == 0 ? s.tbStart : 1 - s.tbStart
    }

    private func winGame(_ p: Int) {
        let wasTiebreak = s.inTiebreak
        s.games[p] += 1
        s.points = [0, 0]
        let g = s.games[p]
        let h = s.games[1 - p]
        let setWon = wasTiebreak || (g >= 6 && g - h >= 2)
        if setWon {
            s.sets.append(s.games)
            s.games = [0, 0]
            s.inTiebreak = false
            s.server = wasTiebreak ? 1 - s.tbStart : 1 - s.server
            let wins: Int = s.sets.filter { (set: [Int]) -> Bool in set[p] > set[1 - p] }.count
            if wins >= 2 { s.winner = p }
        } else {
            s.server = 1 - s.server
            if g == 6 && h == 6 {
                s.inTiebreak = true
                s.tbStart = s.server
            }
        }
    }

    func undo() {
        if let last = undoStack.popLast() {
            s = last
        }
    }

    func reset(server: Int) {
        s = Snapshot()
        s.server = server
        undoStack = []
    }

    func setsWon(_ p: Int) -> Int {
        s.sets.filter { (set: [Int]) -> Bool in set[p] > set[1 - p] }.count
    }

    func pointText(_ p: Int) -> String {
        let a = s.points[p]
        let b = s.points[1 - p]
        if s.inTiebreak { return "\(a)" }
        if a >= 3 && b >= 3 {
            if a == b { return "40" }
            return a > b ? "Ad" : "–"
        }
        let table: [String] = ["0", "15", "30", "40"]
        return table[min(a, 3)]
    }

    var statusText: String {
        if let w = s.winner { return w == 0 ? "You win the match" : "Opponent wins the match" }
        if s.inTiebreak { return "Tiebreak" }
        if s.points[0] >= 3 && s.points[0] == s.points[1] { return "Deuce" }
        return "Set \(s.sets.count + 1)"
    }
}
