import SwiftUI
import Supabase

// MARK: - Rosary

struct RosaryMystery: Identifiable {
    let id = UUID()
    let number: Int
    let name: String
}

struct RosarySet {
    let name: String
    let mysteries: [RosaryMystery]
}

enum Rosary {
    static let joyful = RosarySet(name: "Joyful Mysteries", mysteries: [
        RosaryMystery(number: 1, name: "The Annunciation"),
        RosaryMystery(number: 2, name: "The Visitation"),
        RosaryMystery(number: 3, name: "The Nativity"),
        RosaryMystery(number: 4, name: "The Presentation in the Temple"),
        RosaryMystery(number: 5, name: "The Finding of Jesus in the Temple")
    ])

    static let luminous = RosarySet(name: "Luminous Mysteries", mysteries: [
        RosaryMystery(number: 1, name: "The Baptism of Jesus"),
        RosaryMystery(number: 2, name: "The Wedding at Cana"),
        RosaryMystery(number: 3, name: "The Proclamation of the Kingdom"),
        RosaryMystery(number: 4, name: "The Transfiguration"),
        RosaryMystery(number: 5, name: "The Institution of the Eucharist")
    ])

    static let sorrowful = RosarySet(name: "Sorrowful Mysteries", mysteries: [
        RosaryMystery(number: 1, name: "The Agony in the Garden"),
        RosaryMystery(number: 2, name: "The Scourging at the Pillar"),
        RosaryMystery(number: 3, name: "The Crowning with Thorns"),
        RosaryMystery(number: 4, name: "The Carrying of the Cross"),
        RosaryMystery(number: 5, name: "The Crucifixion")
    ])

    static let glorious = RosarySet(name: "Glorious Mysteries", mysteries: [
        RosaryMystery(number: 1, name: "The Resurrection"),
        RosaryMystery(number: 2, name: "The Ascension"),
        RosaryMystery(number: 3, name: "The Descent of the Holy Spirit"),
        RosaryMystery(number: 4, name: "The Assumption of Mary"),
        RosaryMystery(number: 5, name: "The Coronation of Mary")
    ])

    static func todaysMysteries() -> RosarySet {
        let weekday = Calendar.current.component(.weekday, from: Date())
        switch weekday {
        case 1: return glorious   // Sunday
        case 2: return joyful     // Monday
        case 3: return sorrowful  // Tuesday
        case 4: return glorious   // Wednesday
        case 5: return luminous   // Thursday
        case 6: return sorrowful  // Friday
        case 7: return joyful     // Saturday
        default: return joyful
        }
    }
}

// MARK: - TodayView

struct TodayView: View {
    @Binding var isLoggedIn: Bool

    @State private var sessions: [PrayerSession] = []
    @State private var profile: Profile?
    @State private var lastConfession: Confession?
    @State private var showRosaryDetail = false
    @State private var dailyReadings: DailyReadings?
    @State private var readingsError = false
    @State private var expandedReading: String? = nil
    @State private var showProfile = false

    var goalMinutes: Int { profile?.prayerGoalMinutes ?? 20 }

    var todayMinutes: Int {
        sessions
            .filter { Calendar.current.isDateInToday($0.startedAt) }
            .reduce(0) { $0 + $1.durationMinutes }
    }

    var progress: Double { min(1.0, Double(todayMinutes) / Double(goalMinutes)) }

    var daysSinceConfession: Int? {
        guard let dateStr = lastConfession?.confessionDate,
              let date = ISO8601DateFormatter().date(from: dateStr)
                      ?? DateFormatter.yyyyMMdd.date(from: dateStr)
        else { return nil }
        return Calendar.current.dateComponents([.day], from: date, to: .now).day
    }

    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }

    var todaysMysteries: RosarySet { Rosary.todaysMysteries() }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {

                        // Header
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(greetingText)
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.white)
                                Text(Date().formatted(date: .complete, time: .omitted))
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.6))
                            }
                            Spacer()
                            Button { showProfile = true } label: {
                                Image(systemName: "person.circle")
                                    .font(.title2)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)

                        // Prayer progress
                        TodayCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Label("Prayer", systemImage: "hands.and.sparkles")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.white.opacity(0.7))
                                    Text("\(todayMinutes) / \(goalMinutes) min")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                    Text(todayMinutes >= goalMinutes ? "Daily goal reached" : "\(goalMinutes - todayMinutes) min to go")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.7))
                                }
                                Spacer()
                                ZStack {
                                    Circle()
                                        .stroke(Color.white.opacity(0.2), lineWidth: 6)
                                        .frame(width: 56, height: 56)
                                    Circle()
                                        .trim(from: 0, to: progress)
                                        .stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                                        .frame(width: 56, height: 56)
                                        .rotationEffect(.degrees(-90))
                                        .animation(.easeOut, value: progress)
                                }
                            }
                        }

                        // Confession status
                        TodayCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 6) {
                                    Label("Confession", systemImage: "cross")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.white.opacity(0.7))
                                    if let days = daysSinceConfession {
                                        Text("\(days) days ago")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .foregroundStyle(days > 30 ? Color.orange : Color.white)
                                        Text(days > 30 ? "Consider going soon" : "In good standing")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.7))
                                    } else {
                                        Text("Not logged yet")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .foregroundStyle(.white.opacity(0.5))
                                    }
                                }
                                Spacer()
                                Image(systemName: daysSinceConfession.map { $0 > 30 ? "exclamationmark.circle" : "checkmark.seal.fill" } ?? "questionmark.circle")
                                    .font(.system(size: 32))
                                    .foregroundStyle(daysSinceConfession.map { $0 > 30 ? Color.orange : Color.white } ?? Color.white.opacity(0.4))
                            }
                        }

                        // Rosary mystery of the day
                        Button { showRosaryDetail = true } label: {
                            TodayCard {
                                VStack(alignment: .leading, spacing: 10) {
                                    Label("Rosary — Today's Mysteries", systemImage: "circle.grid.cross")
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(.white.opacity(0.7))
                                    Text(todaysMysteries.name)
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                    VStack(alignment: .leading, spacing: 4) {
                                        ForEach(todaysMysteries.mysteries) { mystery in
                                            Text("\(mystery.number). \(mystery.name)")
                                                .font(.subheadline)
                                                .foregroundStyle(.white.opacity(0.85))
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .buttonStyle(.plain)

                        // Daily Mass Readings
                        TodayCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Daily Mass Readings", systemImage: "book")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white.opacity(0.7))

                                if readingsError {
                                    Text("Could not load readings")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.4))
                                } else if let readings = dailyReadings {
                                    VStack(alignment: .leading, spacing: 8) {
                                        ForEach(readings.readings) { reading in
                                            ReadingRow(
                                                reading: reading,
                                                isExpanded: expandedReading == reading.id
                                            ) {
                                                withAnimation(.easeInOut(duration: 0.2)) {
                                                    expandedReading = expandedReading == reading.id ? nil : reading.id
                                                }
                                            }
                                        }
                                    }
                                } else {
                                    HStack(spacing: 8) {
                                        ProgressView().tint(.white)
                                        Text("Loading readings…")
                                            .font(.subheadline)
                                            .foregroundStyle(.white.opacity(0.5))
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        // Liturgy of the Hours placeholder
                        TodayCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Label("Liturgy of the Hours", systemImage: "clock")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white.opacity(0.7))
                                Text("Coming soon")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationBarHidden(true)
            .task { await loadData() }
            .sheet(isPresented: $showProfile) {
                ProfileSheet(profile: profile, isLoggedIn: $isLoggedIn)
            }
            .sheet(isPresented: $showRosaryDetail) {
                RosaryDetailSheet(mysteries: todaysMysteries)
            }
        }
    }

    func loadData() async {
        do {
            let userId = try await supabase.auth.session.user.id

            async let sessionsResult: [PrayerSession] = supabase
                .from("prayer_sessions")
                .select()
                .eq("user_id", value: userId)
                .order("started_at", ascending: false)
                .execute()
                .value

            async let profileResult: Profile = supabase
                .from("profiles")
                .select()
                .eq("id", value: userId)
                .single()
                .execute()
                .value

            async let confessionResult: [Confession] = supabase
                .from("confessions")
                .select()
                .eq("user_id", value: userId)
                .order("confession_date", ascending: false)
                .limit(1)
                .execute()
                .value

            sessions = try await sessionsResult
            profile = try await profileResult
            lastConfession = try await confessionResult.first
        } catch {
            print("TodayView load error: \(error)")
        }

        do {
            dailyReadings = try await DailyReadingsService.fetch()
        } catch {
            readingsError = true
            print("Readings fetch error: \(error)")
        }
    }
}

// MARK: - Profile sheet

struct ProfileSheet: View {
    let profile: Profile?
    @Binding var isLoggedIn: Bool
    @Environment(\.dismiss) var dismiss
    @State private var isSigningOut = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: 24) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(.top, 32)

                    if let name = profile?.displayName {
                        Text(name)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                    }

                    Spacer()

                    Button {
                        Task {
                            isSigningOut = true
                            try? await supabase.auth.signOut()
                            isLoggedIn = false
                            dismiss()
                        }
                    } label: {
                        HStack {
                            if isSigningOut {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Sign Out")
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    }
                    .disabled(isSigningOut)
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

// MARK: - Reading row

struct ReadingRow: View {
    let reading: DailyReading
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(reading.label)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                        Text(reading.citation)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                }

                if isExpanded {
                    Text(reading.text)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)

        if !isExpanded {
            Divider().overlay(Color.white.opacity(0.1))
        }
    }
}

// MARK: - Reusable card

struct TodayCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(0.1))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
            .padding(.horizontal)
    }
}

// MARK: - Rosary detail sheet

struct RosaryDetailSheet: View {
    let mysteries: RosarySet
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                List {
                    ForEach(mysteries.mysteries) { mystery in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Mystery \(mystery.number)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(mystery.name)
                                .font(.body)
                                .fontWeight(.medium)
                        }
                        .listRowBackground(Color.white.opacity(0.07))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(mysteries.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
