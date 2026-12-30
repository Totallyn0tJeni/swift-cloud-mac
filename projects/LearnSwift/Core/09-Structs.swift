// Lesson 9: Structs
//
// A struct groups values with the things they can do.
// A function that changes the struct must say mutating:
//
//     struct Door {
//         var isOpen = false
//         mutating func open() { isOpen = true }
//     }
//
// YOUR TURN: finish spend. If there is enough money, take it out of the
// balance and return true. If not, change nothing and return false.

struct Wallet {
    var balance: Int

    mutating func spend(_ amount: Int) -> Bool {
        // Replace the next line with your answer.
        return false
    }
}
