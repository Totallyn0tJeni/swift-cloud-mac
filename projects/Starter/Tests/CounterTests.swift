import Testing
@testable import Core

@Test func addingGoesUpByOne() {
    var counter = Counter()
    counter.add()
    #expect(counter.value == 1)
}

@Test func resetGoesBackToZero() {
    var counter = Counter()
    counter.add()
    counter.reset()
    #expect(counter.value == 0)
}
