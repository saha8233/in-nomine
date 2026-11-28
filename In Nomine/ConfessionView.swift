import SwiftUI
import Supabase

struct ConfessionView: View {
    @State private var lastConfession: Confession?
    @State private var showLogConfession = false
    @State private var showExamination = false
    @State private var examinationNotes = ""

    var daysSinceConfession: Int? {
        guard let dateStr = lastConfession?.confessionDate,
              let date = ISO8601DateFormatter().date(from: dateStr) ?? DateFormatter.yyyyMMdd.date(from: dateStr)
        else { return nil }
        return Calendar.current.dateComponents([.day], from: date, to: .now).day
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Full screen background image
                GeometryReader { geo in
                    Image("confession")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }
                .ignoresSafeArea()

                // Dark overlay
                Color.black.opacity(0.6)
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    // Custom title
                    Text("Confession")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 60)

                    Spacer()

                    // Days since confession
                    VStack(spacing: 6) {
                        if let days = daysSinceConfession {
                            Text("\(days)")
                                .font(.system(size: 72, weight: .bold))
                                .foregroundStyle(.white)
                            Text("days since last confession")
                                .font(.title3)
                                .foregroundStyle(.white.opacity(0.85))
                        } else {
                            Text("No confession logged yet")
                                .font(.title3)
                                .foregroundStyle(.white.opacity(0.85))
                        }
                    }

                    Spacer()

                    // Buttons
                    VStack(spacing: 12) {
                        ConfessionMenuButton(title: "Completed Confession", icon: "checkmark.seal.fill") {
                            showLogConfession = true
                        }

                        HStack(spacing: 12) {
                            ConfessionMenuButton(title: "Examination of Conscience", icon: "list.bullet.clipboard") {
                                showExamination = true
                            }
                            ConfessionMenuButton(title: "Track Your Sins", icon: "pencil") {
                                // coming soon
                            }
                        }

                        HStack(spacing: 12) {
                            ConfessionMenuButton(title: "Confession Times", icon: "clock") {
                                // coming soon
                            }
                            ConfessionMenuButton(title: "Readings (beta)", icon: "book") {
                                // coming soon
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                }
            }
            .navigationBarHidden(true)
            .task { await loadLastConfession() }
            .sheet(isPresented: $showLogConfession) {
                LogConfessionView(onSave: { await loadLastConfession() }, initialNotes: examinationNotes)
            }
            .sheet(isPresented: $showExamination) {
                ExaminationView { notes in
                    examinationNotes = notes
                    showLogConfession = true
                }
            }
        }
    }

    func loadLastConfession() async {
        do {
            let userId = try await supabase.auth.session.user.id
            let results: [Confession] = try await supabase
                .from("confessions")
                .select()
                .eq("user_id", value: userId)
                .order("confession_date", ascending: false)
                .limit(1)
                .execute()
                .value
            lastConfession = results.first
        } catch {
            print("Error loading confession: \(error)")
        }
    }
}

struct ConfessionMenuButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Color.white.opacity(0.15))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

extension DateFormatter {
    static let yyyyMMdd: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
