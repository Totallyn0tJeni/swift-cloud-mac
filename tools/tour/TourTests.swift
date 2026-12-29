import XCTest

struct Step {
    let line: Int
    let action: String
    let target: String
    let text: String
}

/// Uses the app the way a person would, following tour.txt.
@MainActor
final class TourTests: XCTestCase {
    private var photoCount = 0

    func testTour() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        for step in tourSteps {
            if let problem = perform(step, in: app) {
                photo("Where it stopped", of: app)
                XCTFail("tour.txt line \(step.line): \(problem)")
                return
            }
        }
    }

    /// Does one step. Returns what went wrong, or nil.
    private func perform(_ step: Step, in app: XCUIApplication) -> String? {
        switch step.action {
        case "tap":
            guard let element = find(step.target, in: [app.buttons, app.descendants(matching: .any)]) else {
                return "there is nothing named '\(step.target)' to tap"
            }
            guard element.isEnabled else { return "'\(step.target)' is switched off" }
            press(element)
        case "type":
            guard let field = find(step.target, in: [app.textFields, app.textViews, app.secureTextFields]) else {
                return "there is no text box named '\(step.target)'"
            }
            press(field)
            field.typeText(step.text)
        case "see":
            if find(step.target, in: [app.descendants(matching: .any)]) == nil {
                return "'\(step.target)' is not on the screen"
            }
        case "gone":
            if find(step.target, in: [app.descendants(matching: .any)], patience: 1) != nil {
                return "'\(step.target)' is still on the screen"
            }
        case "wait":
            Thread.sleep(forTimeInterval: Double(step.target) ?? 1)
        case "photo":
            Thread.sleep(forTimeInterval: 0.7) // let animations settle
            photo(step.target, of: app)
        default:
            return "unknown action '\(step.action)'"
        }
        return nil
    }

    private func find(_ name: String, in places: [XCUIElementQuery], patience: TimeInterval = 5) -> XCUIElement? {
        let named = NSPredicate(
            format: "label == %@ OR identifier == %@ OR title == %@ OR placeholderValue == %@ OR value == %@",
            name, name, name, name, name)
        let deadline = Date().addingTimeInterval(patience)
        repeat {
            for place in places {
                let match = place.matching(named).firstMatch
                if match.exists { return match }
            }
            Thread.sleep(forTimeInterval: 0.25)
        } while Date() < deadline
        return nil
    }

    private func press(_ element: XCUIElement) {
        #if os(macOS)
        element.click()
        #else
        element.tap()
        #endif
    }

    private func photo(_ caption: String, of app: XCUIApplication) {
        photoCount += 1
        #if os(macOS)
        let image = app.windows.firstMatch.screenshot()
        #else
        let image = XCUIScreen.main.screenshot()
        #endif
        let attachment = XCTAttachment(data: image.pngRepresentation, uniformTypeIdentifier: "public.png")
        attachment.name = (photoCount < 10 ? "0" : "") + "\(photoCount) \(caption)"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
