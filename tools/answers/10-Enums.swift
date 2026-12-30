// Lesson 10: Enums (one possible answer)

enum TrafficLight {
    case green, yellow, red

    var next: TrafficLight {
        switch self {
        case .green: return .yellow
        case .yellow: return .red
        case .red: return .green
        }
    }
}
