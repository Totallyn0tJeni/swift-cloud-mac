import SwiftUI

struct CardList: View {
    let model: DeckModel
    @State private var question = ""
    @State private var answer = ""
    @FocusState private var isTyping: Bool

    private var isReady: Bool {
        !question.trimmingCharacters(in: .whitespaces).isEmpty
            && !answer.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        List {
            Section("New card") {
                TextField("Question", text: $question)
                    .focused($isTyping)
                TextField("Answer", text: $answer)
                    .focused($isTyping)
                Button("Add card") {
                    model.add(question: question, answer: answer)
                    question = ""
                    answer = ""
                    isTyping = false
                }
                .disabled(!isReady)
            }
            .autocorrectionDisabled()

            Section("Your cards") {
                ForEach(model.deck.cards) { card in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(card.question)
                                .font(.headline)
                            Text(card.answer)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("Box \(card.box)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button("Delete \(card.question)", systemImage: "trash", role: .destructive) {
                            model.remove(card)
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.borderless)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
