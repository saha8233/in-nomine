import SwiftUI
import Supabase

struct IntercessionsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var intercessions: [Intercession] = []
    @State private var newIntention = ""
    @State private var isAdding = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Add intention...", text: $newIntention)
                        Button {
                            Task { await addIntercession() }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                        }
                        .disabled(newIntention.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                Section("Intentions") {
                    if intercessions.isEmpty {
                        Text("No intentions yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(intercessions) { intercession in
                            HStack {
                                Button {
                                    Task { await toggleAnswered(intercession) }
                                } label: {
                                    Image(systemName: intercession.isAnswered ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(intercession.isAnswered ? .green : .secondary)
                                }
                                Text(intercession.intention)
                                    .strikethrough(intercession.isAnswered)
                                    .foregroundStyle(intercession.isAnswered ? .secondary : .primary)
                            }
                        }
                        .onDelete { indexSet in
                            Task { await deleteIntercessions(at: indexSet) }
                        }
                    }
                }
            }
            .navigationTitle("Intercessions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task { await loadIntercessions() }
        }
    }

    func loadIntercessions() async {
        do {
            let userId = try await supabase.auth.session.user.id
            intercessions = try await supabase
                .from("intercessions")
                .select()
                .eq("user_id", value: userId)
                .order("created_at", ascending: true)
                .execute()
                .value
        } catch {
            print("Error loading intercessions: \(error)")
        }
    }

    func addIntercession() async {
        let intention = newIntention.trimmingCharacters(in: .whitespaces)
        guard !intention.isEmpty else { return }
        do {
            let userId = try await supabase.auth.session.user.id
            try await supabase
                .from("intercessions")
                .insert(["user_id": userId.uuidString, "intention": intention])
                .execute()
            newIntention = ""
            await loadIntercessions()
        } catch {
            print("Error adding intercession: \(error)")
        }
    }

    func toggleAnswered(_ intercession: Intercession) async {
        do {
            try await supabase
                .from("intercessions")
                .update(["is_answered": !intercession.isAnswered])
                .eq("id", value: intercession.id.uuidString)
                .execute()
            await loadIntercessions()
        } catch {
            print("Error toggling intercession: \(error)")
        }
    }

    func deleteIntercessions(at indexSet: IndexSet) async {
        for index in indexSet {
            let intercession = intercessions[index]
            do {
                try await supabase
                    .from("intercessions")
                    .delete()
                    .eq("id", value: intercession.id.uuidString)
                    .execute()
            } catch {
                print("Error deleting intercession: \(error)")
            }
        }
        await loadIntercessions()
    }
}
