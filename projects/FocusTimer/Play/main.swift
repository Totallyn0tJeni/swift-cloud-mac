// A scratch pad. Try things here, then type "swift run Play" in this project's folder.
import Foundation
@testable import Core

let now = Date()
var session = FocusSession()
session.start(at: now)
for minute in stride(from: 0, through: 25, by: 5) {
    print("After \(minute) minutes: \(session.label(at: now.addingTimeInterval(Double(minute) * 60)))")
}
