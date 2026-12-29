import Foundation

/// What the timer is counting down.
enum Phase: String, CaseIterable {
    case focus = "Focus"
    case shortBreak = "Short break"
    case longBreak = "Long break"

    var length: TimeInterval {
        switch self {
        case .focus: return 25 * 60
        case .shortBreak: return 5 * 60
        case .longBreak: return 15 * 60
        }
    }
}

/// The timer's rules. It stores the moment the phase ends instead of counting
/// seconds, so it stays right even if the app was in the background.
struct FocusSession {
    private(set) var phase: Phase = .focus
    private(set) var completedFocuses = 0
    private var endsAt: Date?
    private var pausedRemaining: TimeInterval = Phase.focus.length

    var isRunning: Bool { endsAt != nil }

    func remaining(at now: Date) -> TimeInterval {
        guard let endsAt else { return pausedRemaining }
        return max(0, endsAt.timeIntervalSince(now))
    }

    /// 0 at the start of a phase, 1 at the end.
    func progress(at now: Date) -> Double {
        1 - remaining(at: now) / phase.length
    }

    func label(at now: Date) -> String {
        let seconds = Int(remaining(at: now).rounded(.up))
        let rest = seconds % 60
        return "\(seconds / 60):" + (rest < 10 ? "0\(rest)" : "\(rest)")
    }

    mutating func start(at now: Date) {
        guard !isRunning else { return }
        endsAt = now.addingTimeInterval(pausedRemaining)
    }

    mutating func pause(at now: Date) {
        pausedRemaining = remaining(at: now)
        endsAt = nil
    }

    /// Call this often. When the time is up it moves to the next phase and waits for you.
    mutating func update(at now: Date) {
        guard isRunning, remaining(at: now) == 0 else { return }
        if phase == .focus {
            completedFocuses += 1
            move(to: completedFocuses % 4 == 0 ? .longBreak : .shortBreak)
        } else {
            move(to: .focus)
        }
    }

    /// Goes to a phase without counting the current one as finished.
    mutating func move(to newPhase: Phase) {
        phase = newPhase
        pausedRemaining = newPhase.length
        endsAt = nil
    }
}
