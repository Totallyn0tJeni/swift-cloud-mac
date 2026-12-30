// Lesson 11: Protocols
//
// A protocol is a promise: "anything of this kind has these things".
// SwiftUI is built on one. Every screen promises to be a View.
//
// Square and Rectangle below both promise to have an area, so one function
// can work with a mix of them.
//
// YOUR TURN: add up the area of every shape.

protocol Shape {
    var area: Double { get }
}

struct Square: Shape {
    var side: Double
    var area: Double { side * side }
}

struct Rectangle: Shape {
    var width: Double
    var height: Double
    var area: Double { width * height }
}

func totalArea(of shapes: [any Shape]) -> Double {
    // Replace the next line with your answer.
    return 0
}
