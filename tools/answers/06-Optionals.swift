// Lesson 6: Optionals (one possible answer)

func batteryLabel(_ percent: Int?) -> String {
    if let percent {
        return "\(percent)%"
    } else {
        return "Unknown"
    }
}
