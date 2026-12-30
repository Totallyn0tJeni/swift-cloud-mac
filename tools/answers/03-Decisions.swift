// Lesson 3: Decisions (one possible answer)

func ticketPrice(age: Int) -> Int {
    if age < 13 {
        return 8
    } else if age < 65 {
        return 14
    } else {
        return 10
    }
}
