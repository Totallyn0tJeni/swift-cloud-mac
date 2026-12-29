import Foundation

struct Card: Codable, Identifiable, Equatable {
    var id = UUID()
    var question: String
    var answer: String
    /// How well you know it, from 1 (new) to 5 (learned).
    var box = 1
    /// When you last studied it, as a counter rather than a date.
    var lastTurn = 0
}

/// A stack of cards that shows you the ones you find hard more often.
/// Knowing a card moves it up one box. Missing it sends it back to box 1.
struct Deck: Codable, Equatable {
    static let topBox = 5

    private(set) var cards: [Card] = []
    private var turn = 0

    var learnedCount: Int { cards.filter { $0.box == Deck.topBox }.count }

    /// The hardest card, and among equals the one you saw longest ago.
    var next: Card? {
        cards.min { ($0.box, $0.lastTurn) < ($1.box, $1.lastTurn) }
    }

    /// Adds a card. Returns false if either side is blank.
    @discardableResult
    mutating func add(question: String, answer: String) -> Bool {
        let question = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let answer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !answer.isEmpty else { return false }
        cards.append(Card(question: question, answer: answer))
        return true
    }

    mutating func remove(_ id: Card.ID) {
        cards.removeAll { $0.id == id }
    }

    mutating func review(_ id: Card.ID, knewIt: Bool) {
        guard let index = cards.firstIndex(where: { $0.id == id }) else { return }
        turn += 1
        cards[index].lastTurn = turn
        cards[index].box = knewIt ? min(cards[index].box + 1, Deck.topBox) : 1
    }

    static var starter: Deck {
        var deck = Deck()
        deck.add(question: "What does let do?", answer: "Makes a value that cannot change")
        deck.add(question: "What does var do?", answer: "Makes a value that can change")
        deck.add(question: "What is an optional?", answer: "A value that might be missing")
        return deck
    }
}
