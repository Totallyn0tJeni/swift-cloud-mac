// Lesson 12: Errors (one possible answer)

enum AgeError: Error {
    case notANumber
    case outOfRange
}

func readAge(_ text: String) throws -> Int {
    guard let age = Int(text) else { throw AgeError.notANumber }
    guard age >= 0, age <= 130 else { throw AgeError.outOfRange }
    return age
}
