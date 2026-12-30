// Lesson 8: Closures (one possible answer)

func shout(_ words: [String]) -> [String] {
    return words.filter { $0.count > 3 }.map { $0.uppercased() }
}
