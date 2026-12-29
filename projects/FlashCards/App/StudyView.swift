import SwiftUI

struct StudyView: View {
    let model: DeckModel
    @State private var isAnswerShown = false

    var body: some View {
        VStack(spacing: 28) {
            if let card = model.deck.next {
                Spacer()
                VStack(spacing: 20) {
                    Text(card.question)
                        .font(.title.bold())
                    if isAnswerShown {
                        Divider()
                        Text(card.answer)
                            .font(.title2)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(32)
                .frame(maxWidth: 460, minHeight: 220)
                .background(.orange.opacity(0.15), in: RoundedRectangle(cornerRadius: 24))

                if isAnswerShown {
                    HStack(spacing: 16) {
                        Button("Not yet") { finish(card, knewIt: false) }
                            .buttonStyle(.bordered)
                        Button("I knew it") { finish(card, knewIt: true) }
                            .buttonStyle(.borderedProminent)
                    }
                    .controlSize(.large)
                } else {
                    Button("Show answer") { isAnswerShown = true }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                }
                Spacer()
                Text("Learned \(model.deck.learnedCount) of \(model.deck.cards.count)")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func finish(_ card: Card, knewIt: Bool) {
        model.review(card, knewIt: knewIt)
        isAnswerShown = false
    }
}
