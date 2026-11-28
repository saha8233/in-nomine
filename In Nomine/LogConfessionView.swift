import SwiftUI
import Supabase

struct LogConfessionView: View {
    var onSave: () async -> Void
    var initialNotes: String = ""

    @Environment(\.dismiss) private var dismiss
    @State private var confessionDate = Date()
    @State private var notes = ""
    @State private var isSaving = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Confession Date") {
                    DatePicker("Date", selection: $confessionDate, displayedComponents: .date)
                }

                Section("Examination Notes (optional)") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .onAppear { if notes.isEmpty { notes = initialNotes } }
            .navigationTitle("Log Confession")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(isSaving)
                }
            }
        }
    }

    func save() async {
        isSaving = true
        defer { isSaving = false }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: confessionDate)

        do {
            let userId = try await supabase.auth.session.user.id
            try await supabase
                .from("confessions")
                .insert([
                    "user_id": userId.uuidString,
                    "confession_date": dateStr,
                    "examination_notes": notes.isEmpty ? "" : notes
                ])
                .execute()
            await onSave()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
