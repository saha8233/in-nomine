import SwiftUI

// MARK: - Data

struct ExaminationQuestion: Identifiable {
    let id = UUID()
    let text: String
}

struct ExaminationCommandment: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let questions: [ExaminationQuestion]
}

enum Examination {
    static let commandments: [ExaminationCommandment] = [
        ExaminationCommandment(number: 1, title: "I am the Lord your God — you shall have no other gods before me", questions: [
            ExaminationQuestion(text: "Have I neglected daily prayer?"),
            ExaminationQuestion(text: "Have I doubted or denied my Catholic faith?"),
            ExaminationQuestion(text: "Have I engaged in superstition, the occult, or fortune-telling?"),
            ExaminationQuestion(text: "Have I placed money, work, or pleasure above God?"),
            ExaminationQuestion(text: "Have I despaired of God's mercy or presumed upon it?")
        ]),
        ExaminationCommandment(number: 2, title: "You shall not take the name of the Lord in vain", questions: [
            ExaminationQuestion(text: "Have I used God's name carelessly, in anger, or as a curse?"),
            ExaminationQuestion(text: "Have I spoken disrespectfully of God, Mary, or the saints?"),
            ExaminationQuestion(text: "Have I broken a solemn oath or vow made before God?")
        ]),
        ExaminationCommandment(number: 3, title: "Remember the Sabbath day, to keep it holy", questions: [
            ExaminationQuestion(text: "Have I missed Mass on Sunday or a holy day without serious reason?"),
            ExaminationQuestion(text: "Have I been distracted, late, or irreverent at Mass?"),
            ExaminationQuestion(text: "Have I failed to rest and give the Lord's Day to God and family?")
        ]),
        ExaminationCommandment(number: 4, title: "Honor your father and your mother", questions: [
            ExaminationQuestion(text: "Have I been disrespectful or disobedient to my parents?"),
            ExaminationQuestion(text: "Have I neglected my responsibilities to my spouse or children?"),
            ExaminationQuestion(text: "Have I failed to care for elderly or ailing family members?"),
            ExaminationQuestion(text: "Have I been a poor example of faith to those in my care?")
        ]),
        ExaminationCommandment(number: 5, title: "You shall not kill", questions: [
            ExaminationQuestion(text: "Have I harbored hatred, resentment, or lasting anger toward anyone?"),
            ExaminationQuestion(text: "Have I wished harm upon another person?"),
            ExaminationQuestion(text: "Have I been physically violent toward anyone?"),
            ExaminationQuestion(text: "Have I harmed my own health through substance abuse or recklessness?"),
            ExaminationQuestion(text: "Have I had, encouraged, or assisted in an abortion?"),
            ExaminationQuestion(text: "Have I failed to forgive someone who wronged me?")
        ]),
        ExaminationCommandment(number: 6, title: "You shall not commit adultery", questions: [
            ExaminationQuestion(text: "Have I been unfaithful to my spouse in thought or action?"),
            ExaminationQuestion(text: "Have I deliberately viewed pornography?"),
            ExaminationQuestion(text: "Have I engaged in sexual activity outside of marriage?"),
            ExaminationQuestion(text: "Have I used artificial contraception?"),
            ExaminationQuestion(text: "Have I been immodest in dress or behavior?")
        ]),
        ExaminationCommandment(number: 7, title: "You shall not steal", questions: [
            ExaminationQuestion(text: "Have I stolen, taken, or kept something that belongs to another?"),
            ExaminationQuestion(text: "Have I cheated, defrauded, or been dishonest in business?"),
            ExaminationQuestion(text: "Have I failed to return borrowed items or money?"),
            ExaminationQuestion(text: "Have I been uncharitable toward the poor?"),
            ExaminationQuestion(text: "Have I wasted the gifts and resources God has given me?")
        ]),
        ExaminationCommandment(number: 8, title: "You shall not bear false witness", questions: [
            ExaminationQuestion(text: "Have I lied, deceived, or misled another person?"),
            ExaminationQuestion(text: "Have I gossiped or spread rumors about someone?"),
            ExaminationQuestion(text: "Have I damaged another's reputation unfairly?"),
            ExaminationQuestion(text: "Have I failed to keep a confidence I was trusted with?"),
            ExaminationQuestion(text: "Have I been hypocritical in my faith?")
        ]),
        ExaminationCommandment(number: 9, title: "You shall not covet your neighbor's spouse", questions: [
            ExaminationQuestion(text: "Have I deliberately entertained impure thoughts?"),
            ExaminationQuestion(text: "Have I been jealous of another's marriage or family?"),
            ExaminationQuestion(text: "Have I been emotionally unfaithful to my spouse?")
        ]),
        ExaminationCommandment(number: 10, title: "You shall not covet your neighbor's goods", questions: [
            ExaminationQuestion(text: "Have I been envious of another's success, wealth, or talents?"),
            ExaminationQuestion(text: "Have I allowed greed or materialism to govern my choices?"),
            ExaminationQuestion(text: "Have I been ungrateful for what God has given me?"),
            ExaminationQuestion(text: "Have I allowed comparison to others to rob me of peace?")
        ])
    ]
}

// MARK: - View

struct ExaminationView: View {
    var onLogConfession: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var marked: Set<UUID> = []
    @State private var expandedCommandment: UUID? = nil

    var markedCount: Int { marked.count }

    var formattedNotes: String {
        Examination.commandments.compactMap { commandment in
            let hits = commandment.questions.filter { marked.contains($0.id) }
            guard !hits.isEmpty else { return nil }
            let lines = hits.map { "• \($0.text)" }.joined(separator: "\n")
            return "\(commandment.number). \(commandment.title)\n\(lines)"
        }.joined(separator: "\n\n")
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 12) {
                        Text("Review each commandment and mark anything that applies to you.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .padding(.top, 8)

                        ForEach(Examination.commandments) { commandment in
                            CommandmentSection(
                                commandment: commandment,
                                marked: $marked,
                                isExpanded: expandedCommandment == commandment.id
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    expandedCommandment = expandedCommandment == commandment.id
                                        ? nil : commandment.id
                                }
                            }
                        }

                        // Spacer so content isn't hidden behind footer
                        Color.clear.frame(height: 100)
                    }
                    .padding(.bottom)
                }

                // Sticky footer
                VStack(spacing: 0) {
                    Divider().overlay(Color.white.opacity(0.1))
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(markedCount) item\(markedCount == 1 ? "" : "s") marked")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                            if markedCount == 0 {
                                Text("Tap questions that apply to you")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                        }
                        Spacer()
                        Button {
                            onLogConfession(formattedNotes)
                            dismiss()
                        } label: {
                            Text("Log Confession")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.white.opacity(0.15))
                                .foregroundStyle(.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial.opacity(0.6))
                }
            }
            .navigationTitle("Examination of Conscience")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
                ToolbarItem(placement: .destructiveAction) {
                    if markedCount > 0 {
                        Button("Clear") { marked.removeAll() }
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
            }
        }
    }
}

// MARK: - Commandment section

struct CommandmentSection: View {
    let commandment: ExaminationCommandment
    @Binding var marked: Set<UUID>
    let isExpanded: Bool
    let onToggle: () -> Void

    var markedInSection: Int {
        commandment.questions.filter { marked.contains($0.id) }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: onToggle) {
                HStack(spacing: 12) {
                    Text("\(commandment.number)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(width: 20)

                    Text(commandment.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if markedInSection > 0 {
                        Text("\(markedInSection)")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundStyle(.black)
                            .frame(width: 20, height: 20)
                            .background(Color.white)
                            .clipShape(Circle())
                    }

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.4))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .buttonStyle(.plain)

            // Questions
            if isExpanded {
                VStack(spacing: 0) {
                    Divider().overlay(Color.white.opacity(0.08)).padding(.horizontal)

                    ForEach(commandment.questions) { question in
                        QuestionRow(
                            question: question,
                            isMarked: marked.contains(question.id)
                        ) {
                            if marked.contains(question.id) {
                                marked.remove(question.id)
                            } else {
                                marked.insert(question.id)
                            }
                        }
                    }
                }
            }
        }
        .background(Color.white.opacity(0.07))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(markedInSection > 0 ? 0.25 : 0.1), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}

// MARK: - Question row

struct QuestionRow: View {
    let question: ExaminationQuestion
    let isMarked: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isMarked ? "checkmark.circle.fill" : "circle")
                    .font(.body)
                    .foregroundStyle(isMarked ? .white : .white.opacity(0.3))
                    .padding(.top, 1)

                Text(question.text)
                    .font(.subheadline)
                    .foregroundStyle(isMarked ? .white : .white.opacity(0.75))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}
