import Foundation
import Testing
@testable import Core

private let start = Date(timeIntervalSince1970: 0)
private func after(_ seconds: TimeInterval) -> Date { start.addingTimeInterval(seconds) }

@Test func startsPausedAtTwentyFiveMinutes() {
    let session = FocusSession()
    #expect(!session.isRunning)
    #expect(session.label(at: start) == "25:00")
}

@Test func countsDown() {
    var session = FocusSession()
    session.start(at: start)
    #expect(session.label(at: after(61)) == "23:59")
}

@Test func pausingKeepsTheTimeLeft() {
    var session = FocusSession()
    session.start(at: start)
    session.pause(at: after(60))
    #expect(session.label(at: after(5000)) == "24:00")
    session.start(at: after(5000))
    #expect(session.label(at: after(5060)) == "23:00")
}

@Test func finishingFocusLeadsToAShortBreak() {
    var session = FocusSession()
    session.start(at: start)
    session.update(at: after(25 * 60))
    #expect(session.phase == .shortBreak)
    #expect(session.completedFocuses == 1)
    #expect(!session.isRunning)
}

@Test func everyFourthFocusEarnsALongBreak() {
    var session = FocusSession()
    var now = start
    for round in 1...4 {
        session.move(to: .focus)
        session.start(at: now)
        now += 25 * 60
        session.update(at: now)
        #expect(session.phase == (round == 4 ? .longBreak : .shortBreak))
    }
}
