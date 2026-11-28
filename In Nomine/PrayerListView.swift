import SwiftUI
import Supabase

struct PrayerListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var prayers: [Prayer] = []

    var body: some View {
        NavigationStack {
            Group {
                if prayers.isEmpty {
                    ProgressView()
                } else {
                    List(prayers) { prayer in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(prayer.name)
                                .font(.body)
                            if let desc = prayer.description {
                                Text(desc)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle("Prayer List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task { await loadPrayers() }
        }
    }

    func loadPrayers() async {
        do {
            prayers = try await supabase
                .from("prayers")
                .select()
                .order("sort_order")
                .execute()
                .value
        } catch {
            print("Error loading prayers: \(error)")
        }
    }
}
