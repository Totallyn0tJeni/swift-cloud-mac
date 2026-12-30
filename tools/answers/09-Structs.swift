// Lesson 9: Structs (one possible answer)

struct Wallet {
    var balance: Int

    mutating func spend(_ amount: Int) -> Bool {
        if amount > balance {
            return false
        }
        balance -= amount
        return true
    }
}
