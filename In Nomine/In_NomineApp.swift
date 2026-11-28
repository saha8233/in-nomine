import SwiftUI
import Supabase

@main
struct In_NomineApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    @State private var isLoggedIn = false

    var body: some View {
        Group {
            if isLoggedIn {
                MainTabView(isLoggedIn: $isLoggedIn)
            } else {
                AuthView(isLoggedIn: $isLoggedIn)
            }
        }
        .task {
            isLoggedIn = supabase.auth.currentSession != nil
        }
    }
}
