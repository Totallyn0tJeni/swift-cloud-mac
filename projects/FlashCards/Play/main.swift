// A scratch pad. Try things here, then type "swift run Play" in this project's folder.
@testable import Core

var deck = Deck.starter
for round in 1...6 {
    guard let card = deck.next else { break }
    let knewIt = round % 2 == 0
    print("\(round). \(card.question) \(knewIt ? "knew it" : "missed it")")
    deck.review(card.id, knewIt: knewIt)
}
