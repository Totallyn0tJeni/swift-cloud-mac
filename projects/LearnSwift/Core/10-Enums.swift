// Lesson 10: Enums
//
// An enum is one choice from a fixed list. switch must cover every choice,
// so Swift warns you if you forget one:
//
//     switch size {
//     case .small: return 1
//     case .large: return 2
//     }
//
// YOUR TURN: finish next. Green goes to yellow, yellow to red, red to green.

enum TrafficLight {
    case green, yellow, red

    var next: TrafficLight {
        // Replace the next line with your answer.
        return self
    }
}
