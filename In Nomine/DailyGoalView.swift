import SwiftUI
import Supabase

struct DailyGoalView: View {
    let currentGoal: Int
    var onSave: () async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var goalMinutes: Int = 20

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily Prayer Goal") {
                    Stepper("\(goalMinutes) minutes", value: $goalMinutes, in: 5...120, step: 5)
                }
            }
            .navigationTitle("Daily Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                }
            }
            .onAppear {
                goalMinutes = currentGoal > 0 ? currentGoal : 20
            }
        }
    }

    func save() async {
        do {
            let userId = try await supabase.auth.session.user.id
            try await supabase
                .from("profiles")
                .update(["prayer_goal_minutes": goalMinutes])
                .eq("id", value: userId.uuidString)
                .execute()
            await onSave()
            dismiss()
        } catch {
            print("Error saving goal: \(error)")
        }
    }
}
