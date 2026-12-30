// Lesson 12: Errors
//
// A function marked throws can stop and say what went wrong:
//
//     throw AgeError.notANumber
//
// guard checks something and leaves early if it is not true:
//
//     guard let number = Int("42") else { throw AgeError.notANumber }
//     // number is ready to use down here
//
// YOUR TURN: turn text into an age. Throw notANumber for text like "ten",
// and outOfRange for anything below 0 or above 130.

enum AgeError: Error {
    case notANumber
    case outOfRange
}

func readAge(_ text: String) throws -> Int {
    // Replace the next line with your answer.
    return -1
}
