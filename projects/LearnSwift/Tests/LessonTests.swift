// These check your answers. You do not need to change this file.
import Testing
@testable import Core

@Test("Lesson 1: Text") func lesson01() {
    #expect(greeting(for: "Ada") == "Hello, Ada!")
    #expect(greeting(for: "Grace") == "Hello, Grace!")
}

@Test("Lesson 2: Numbers") func lesson02() {
    #expect(average(of: 7, and: 8) == 7.5)
    #expect(average(of: 10, and: 20) == 15)
}

@Test("Lesson 3: Decisions", arguments: [(5, 8), (12, 8), (13, 14), (64, 14), (65, 10), (90, 10)])
func lesson03(age: Int, price: Int) {
    #expect(ticketPrice(age: age) == price)
}

@Test("Lesson 4: Loops") func lesson04() {
    #expect(factorial(of: 1) == 1)
    #expect(factorial(of: 4) == 24)
    #expect(factorial(of: 6) == 720)
}

@Test("Lesson 5: Arrays") func lesson05() {
    #expect(passing([80, 32, 50]) == [80, 50])
    #expect(passing([49]) == [])
}

@Test("Lesson 6: Optionals") func lesson06() {
    #expect(batteryLabel(80) == "80%")
    #expect(batteryLabel(nil) == "Unknown")
}

@Test("Lesson 7: Dictionaries") func lesson07() {
    #expect(countWords(["hi", "yo", "hi"]) == ["hi": 2, "yo": 1])
}

@Test("Lesson 8: Closures") func lesson08() {
    #expect(shout(["go", "swift"]) == ["SWIFT"])
    #expect(shout(["cat", "bird", "whale"]) == ["BIRD", "WHALE"])
}

@Test("Lesson 9: Structs") func lesson09() {
    var wallet = Wallet(balance: 20)
    let bought = wallet.spend(15)
    #expect(bought == true)
    #expect(wallet.balance == 5)
    let boughtAgain = wallet.spend(6)
    #expect(boughtAgain == false)
    #expect(wallet.balance == 5)
    let spentTheRest = wallet.spend(5)
    #expect(spentTheRest == true)
    #expect(wallet.balance == 0)
}

@Test("Lesson 10: Enums") func lesson10() {
    #expect(TrafficLight.green.next == .yellow)
    #expect(TrafficLight.yellow.next == .red)
    #expect(TrafficLight.red.next == .green)
}

@Test("Lesson 11: Protocols") func lesson11() {
    #expect(totalArea(of: [Square(side: 2), Rectangle(width: 3, height: 4)]) == 16)
}

@Test("Lesson 12: Errors") func lesson12() throws {
    #expect(try readAge("18") == 18)
    #expect(try readAge("0") == 0)
    #expect(try readAge("130") == 130)
    #expect(throws: AgeError.notANumber) { try readAge("ten") }
    #expect(throws: AgeError.outOfRange) { try readAge("-1") }
    #expect(throws: AgeError.outOfRange) { try readAge("131") }
}
