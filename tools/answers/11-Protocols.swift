// Lesson 11: Protocols (one possible answer)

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
    var total = 0.0
    for shape in shapes {
        total += shape.area
    }
    return total
}
