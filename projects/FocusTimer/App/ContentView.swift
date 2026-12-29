import SwiftUI

struct ContentView: View {
    @State private var session = FocusSession()
    @State private var now = Date()
    private let clock = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    private var tint: Color {
        session.phase == .focus ? .indigo : .teal
    }

    var body: some View {
        VStack(spacing: 32) {
            Text(session.phase.rawValue)
                .font(.title.bold())

            ZStack {
                Circle()
                    .stroke(tint.opacity(0.2), lineWidth: 16)
                Circle()
                    .trim(from: 0, to: 1 - session.progress(at: now))
                    .stroke(tint, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(session.label(at: now))
                    .font(.system(size: 60, weight: .semibold, design: .rounded))
                    .monospacedDigit()
            }
            .frame(width: 260, height: 260)

            Button(session.isRunning ? "Pause" : "Start") {
                now = Date()
                if session.isRunning {
                    session.pause(at: now)
                } else {
                    session.start(at: now)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(tint)

            HStack {
                ForEach(Phase.allCases, id: \.self) { phase in
                    Button(phase.rawValue) {
                        session.move(to: phase)
                    }
                    .disabled(phase == session.phase)
                }
            }
            .buttonStyle(.bordered)

            Text("Focus sessions finished: \(session.completedFocuses)")
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onReceive(clock) { time in
            now = time
            session.update(at: time)
        }
    }
}
