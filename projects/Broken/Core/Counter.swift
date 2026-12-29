/// The rules of your app live in Core. No buttons or colours here, so it is easy to test.
struct Counter {
    private(set) var value = 0

    mutating func add() {
        value += 1
    }

    mutating func reset() {
        value = 0
    }
}
