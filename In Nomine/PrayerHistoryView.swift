import SwiftUI

struct PrayerHistoryView: View {
    let sessions: [PrayerSession]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    ContentUnavailableView("No Prayer Sessions", systemImage: "clock", description: Text("Your logged prayer sessions will appear here."))
                } else {
                    List(sessions) { session in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.startedAt, style: .date)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            HStack {
                                Text(session.startedAt, style: .time)
                                Text("→")
                                Text(session.endedAt, style: .time)
                                Spacer()
                                Text("\(session.durationMinutes) min")
                                    .fontWeight(.medium)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("Prayer History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
