import Foundation
import Testing
@testable import Core

@Test func blankCardsAreRefused() {
    var deck = Deck()
    let blankQuestion = deck.add(question: "  ", answer: "Something")
    let blankAnswer = deck.add(question: "Something", answer: "\n")
    #expect(!blankQuestion)
    #expect(!blankAnswer)
    #expect(deck.cards.isEmpty)
}

@Test func spacesAroundTheWordsAreRemoved() {
    var deck = Deck()
    deck.add(question: " Hello ", answer: "Hi\n")
    #expect(deck.cards.first?.question == "Hello")
    #expect(deck.cards.first?.answer == "Hi")
}

@Test func missedCardsComeBackBeforeKnownOnes() throws {
    var deck = Deck.starter
    let first = try #require(deck.next)
    deck.review(first.id, knewIt: false)
    let second = try #require(deck.next)
    #expect(second.id != first.id)
    deck.review(second.id, knewIt: true)
    let third = try #require(deck.next)
    deck.review(third.id, knewIt: true)
    #expect(deck.next?.id == first.id)
}

@Test func missingACardSendsItBackToTheStart() throws {
    var deck = Deck()
    deck.add(question: "A", answer: "B")
    let id = try #require(deck.next).id
    for _ in 1...10 { deck.review(id, knewIt: true) }
    #expect(deck.cards[0].box == Deck.topBox)
    #expect(deck.learnedCount == 1)
    deck.review(id, knewIt: false)
    #expect(deck.cards[0].box == 1)
    #expect(deck.learnedCount == 0)
}

@Test func removingTakesOutOnlyThatCard() {
    var deck = Deck.starter
    let id = deck.cards[1].id
    deck.remove(id)
    #expect(deck.cards.count == 2)
    #expect(!deck.cards.contains { $0.id == id })
}

@Test func anEmptyDeckHasNothingToStudy() {
    #expect(Deck().next == nil)
}

@Test func savingAndLoadingGivesTheSameDeck() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let file = DeckFile(url: folder.appendingPathComponent("deck.json"))
    #expect(try file.load() == nil)
    var deck = Deck.starter
    deck.review(deck.cards[0].id, knewIt: true)
    try file.save(deck)
    #expect(try file.load() == deck)
}
