import Foundation

/// Saves a deck to a file and reads it back.
struct DeckFile {
    let url: URL

    /// Returns nil the first time, when there is no file yet.
    func load() throws -> Deck? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        return try JSONDecoder().decode(Deck.self, from: Data(contentsOf: url))
    }

    func save(_ deck: Deck) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(deck).write(to: url, options: .atomic)
    }
}
