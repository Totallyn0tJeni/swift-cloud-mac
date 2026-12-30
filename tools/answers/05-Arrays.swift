// Lesson 5: Arrays (one possible answer)

func passing(_ scores: [Int]) -> [Int] {
    var result: [Int] = []
    for score in scores {
        if score >= 50 {
            result.append(score)
        }
    }
    return result
}
