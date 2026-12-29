import SwiftUI

struct ContentView: View {
    @State private var counter = Counter()

    var body: some View {
        VStack(spacing: 24) {
            Text("TEMPLATE")
                .font(.largeTitle.bold())
            Text("\(counter.value)")
                .font(.system(size: 80, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Button("Add one") {
                counter.add()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Button("Reset") {
                counter.reset()
            }
            .disabled(counter.value == 0)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
