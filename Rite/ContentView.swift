import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Group {
            if appState.isOnboardingComplete {
                MainTabView()
                    .sheet(isPresented: $appState.showRiteGate) {
                        RitualGateView()
                    }
            } else {
                OnboardingView(onboardingComplete: $appState.isOnboardingComplete)
            }
        }
        .task {
            // Configure the JournalManager with SwiftData context
            JournalManager.shared.configure(context: modelContext)
        }
        .onOpenURL { url in
            // Handle deep link from shield action or widget
            if url.scheme == "rite" && url.host == "gate" {
                appState.showRiteGate = true
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [RiteEntry.self], inMemory: true)
        .environmentObject(AppState())
        .environmentObject(RiteStore.shared)
        .environmentObject(SessionManager.shared)
        .environmentObject(AuthorizationManager())
}
