import Foundation
import Observation

/// Connects the deck to the screens and saves it after every change.
@MainActor
@Observable
final class DeckModel {
    private(set) var deck: Deck
    private(set) var problem: String?
    private let file: DeckFile

    init() {
        file = DeckFile(url: URL.applicationSupportDirectory.appending(path: "FlashCards/deck.json"))
        do {
            deck = try file.load() ?? .starter
        } catch {
            // Keep the unreadable file safe instead of saving over it.
            let backup = file.url.deletingPathExtension().appendingPathExtension("damaged.json")
            try? FileManager.default.removeItem(at: backup)
            try? FileManager.default.moveItem(at: file.url, to: backup)
            deck = .starter
            problem = "Your saved cards could not be read, so this is a fresh deck."
        }
    }

    func add(question: String, answer: String) {
        change { $0.add(question: question, answer: answer) }
    }

    func remove(_ card: Card) {
        change { $0.remove(card.id) }
    }

    func review(_ card: Card, knewIt: Bool) {
        change { $0.review(card.id, knewIt: knewIt) }
    }

    private func change(_ edit: (inout Deck) -> Void) {
        edit(&deck)
        do {
            try file.save(deck)
            problem = nil
        } catch {
            problem = "Your cards could not be saved: \(error.localizedDescription)"
        }
    }
}
