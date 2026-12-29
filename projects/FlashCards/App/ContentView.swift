import SwiftUI

struct ContentView: View {
    @State private var model = DeckModel()
    @State private var isStudying = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(isStudying ? "Study" : "Flash cards")
                    .font(.largeTitle.bold())
                Spacer()
                Button(isStudying ? "Done" : "Start studying") {
                    isStudying.toggle()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isStudying && model.deck.cards.isEmpty)
            }
            .padding()

            if let problem = model.problem {
                Text(problem)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            if isStudying {
                StudyView(model: model)
            } else {
                CardList(model: model)
            }
        }
        .tint(.orange)
    }
}
