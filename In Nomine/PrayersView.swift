import SwiftUI
import Supabase

struct PrayersView: View {
    @State private var sessions: [PrayerSession] = []
    @State private var profile: Profile?
    @State private var showLogPrayer = false
    @State private var showHistory = false
    @State private var showPrayerList = false
    @State private var showIntercessions = false
    @State private var showGoalPicker = false

    var goalMinutes: Int { profile?.prayerGoalMinutes ?? 20 }

    var todayMinutes: Int {
        sessions
            .filter { Calendar.current.isDateInToday($0.startedAt) }
            .reduce(0) { $0 + $1.durationMinutes }
    }

    var minutesLeft: Int { max(0, goalMinutes - todayMinutes) }
    var progress: Double { min(1.0, Double(todayMinutes) / Double(goalMinutes)) }

    var body: some View {
        NavigationStack {
            ZStack {
                // Full screen background image
                GeometryReader { geo in
                    Image("prayer")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }
                .ignoresSafeArea()

                // Dark overlay for readability
                Color.black.opacity(0.55)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {

                        // Custom title
                        Text("Prayers")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.top, 8)

                        // Progress card
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 10)
                                    .frame(width: 110, height: 110)
                                Circle()
                                    .trim(from: 0, to: progress)
                                    .stroke(Color.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                    .frame(width: 110, height: 110)
                                    .rotationEffect(.degrees(-90))
                                    .animation(.easeOut, value: progress)
                                VStack(spacing: 2) {
                                    Text("\(todayMinutes)")
                                        .font(.system(size: 32, weight: .bold))
                                        .foregroundStyle(.white)
                                    Text("min today")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                            }

                            if minutesLeft > 0 {
                                Text("\(minutesLeft) min left to reach your daily goal")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.9))
                            } else {
                                Text("Daily goal reached!")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                            }
                        }
                        .padding(.vertical, 24)

                        // Action buttons
                        VStack(spacing: 12) {
                            HStack(spacing: 12) {
                                PrayerMenuButton(title: "Log Prayer", icon: "plus.circle.fill") {
                                    showLogPrayer = true
                                }
                                PrayerMenuButton(title: "History", icon: "clock.fill") {
                                    showHistory = true
                                }
                            }

                            HStack(spacing: 12) {
                                PrayerMenuButton(title: "Prayer List", icon: "list.bullet") {
                                    showPrayerList = true
                                }
                                PrayerMenuButton(title: "Intercessions", icon: "heart.fill") {
                                    showIntercessions = true
                                }
                            }

                            HStack(spacing: 12) {
                                PrayerMenuButton(title: "Daily Goal", icon: "target") {
                                    showGoalPicker = true
                                }
                                PrayerMenuButton(title: "Ways to Pray", icon: "book.fill") {
                                    // coming soon
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationBarHidden(true)
            .task { await loadData() }
            .sheet(isPresented: $showLogPrayer) {
                LogPrayerView { await loadData() }
            }
            .sheet(isPresented: $showHistory) {
                PrayerHistoryView(sessions: sessions)
            }
            .sheet(isPresented: $showPrayerList) {
                PrayerListView()
            }
            .sheet(isPresented: $showIntercessions) {
                IntercessionsView()
            }
            .sheet(isPresented: $showGoalPicker) {
                DailyGoalView(currentGoal: goalMinutes) { await loadData() }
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

            sessions = try await sessionsResult
            profile = try await profileResult
        } catch {
            print("Error loading data: \(error)")
        }
    }
}

struct PrayerMenuButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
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
