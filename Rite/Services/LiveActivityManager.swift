import Foundation
import ActivityKit

public class LiveActivityManager {
    public static let shared = LiveActivityManager()
    
    #if canImport(ActivityKit)
    private var currentActivity: Activity<RiteSessionAttributes>?
    #endif

    private init() {}

    public func startSession(endsAt: Date) {
        #if canImport(ActivityKit)
        let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
        let state = RiteSessionAttributes.ContentState(
            endsAt: endsAt,
            ritesToday: defaults.integer(forKey: "ritesToday"),
            streakDays: defaults.integer(forKey: "streakDays")
        )
        let attributes = RiteSessionAttributes()

        do {
            // Activity.request in iOS 16.2+
            let content = ActivityContent(state: state, staleDate: endsAt)
            currentActivity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            print("Live Activity started successfully")
        } catch {
            print("Live Activity error: \(error)")
        }
        #endif
    }

    public func endSession() {
        #if canImport(ActivityKit)
        guard let activity = currentActivity else { return }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            self.currentActivity = nil
            print("Live Activity ended")
        }
        #endif
    }
}
