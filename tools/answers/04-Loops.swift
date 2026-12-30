// Lesson 4: Loops (one possible answer)

func factorial(of limit: Int) -> Int {
    var result = 1
    for number in 1...limit {
        result *= number
    }
    return result
}
