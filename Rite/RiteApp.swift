import SwiftUI
import SwiftData

@main
struct RiteApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var appState = AppState()
    @StateObject private var store = RiteStore.shared
    @StateObject private var session = SessionManager.shared
    @StateObject private var auth = AuthorizationManager()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            RiteEntry.self,
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(store)
                .environmentObject(session)
                .environmentObject(auth)
                .preferredColorScheme(.dark)
                .onChange(of: scenePhase) { oldValue, newValue in
                    if newValue == .active {
                        store.applyBlock()
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
