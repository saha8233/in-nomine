import SwiftUI
import Supabase

struct LogPrayerView: View {
    var onSave: () async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var startTime = Date().addingTimeInterval(-1800) // default 30 min ago
    @State private var endTime = Date()
    @State private var isSaving = false
    @State private var errorMessage = ""

    var durationMinutes: Int {
        max(0, Int(endTime.timeIntervalSince(startTime) / 60))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Prayer Time") {
                    DatePicker("Start", selection: $startTime, displayedComponents: [.date, .hourAndMinute])
                    DatePicker("End", selection: $endTime, displayedComponents: [.date, .hourAndMinute])
                }

                Section {
                    HStack {
                        Text("Duration")
                        Spacer()
                        Text("\(durationMinutes) min")
                            .foregroundStyle(.secondary)
                    }
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("Log Prayer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(isSaving || durationMinutes <= 0)
                }
            }
        }
    }

    func save() async {
        isSaving = true
        defer { isSaving = false }

        do {
            let userId = try await supabase.auth.session.user.id
            try await supabase
                .from("prayer_sessions")
                .insert([
                    "user_id": userId.uuidString,
                    "started_at": ISO8601DateFormatter().string(from: startTime),
                    "ended_at": ISO8601DateFormatter().string(from: endTime)
                ])
                .execute()
            await onSave()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
