import Foundation
import Combine
import SwiftUI

public enum SessionState: Equatable {
    case idle
    case inRitual
    case active(endsAt: Date)
}

public class SessionManager: ObservableObject {
    public static let shared = SessionManager()
    
    @Published public var state: SessionState = .idle
    @Published public var selectedSessionLength: Int = 20  // minutes
    @Published public var selectedIntent: IntentTag = .boredom

    private var sessionTimer: Timer?
    private let store = RiteStore.shared
    private let defaults = UserDefaults(suiteName: "group.com.rite.shared")!

    private init() {
        loadSessionState()
    }

    private func loadSessionState() {
        if let sessionLengthVal = defaults.value(forKey: "selectedSessionLength") as? Int {
            selectedSessionLength = sessionLengthVal
        }
        
        if let endsAtVal = defaults.object(forKey: "sessionEndsAt") as? Date {
            if endsAtVal > Date() {
                state = .active(endsAt: endsAtVal)
                store.sessionActive = true
                scheduleTimer(endsAt: endsAtVal)
            } else {
                defaults.removeObject(forKey: "sessionEndsAt")
                state = .idle
                store.sessionActive = false
            }
        }
    }

    public func startRitual() {
        state = .inRitual
    }

    public func completeRitual(intentTag: IntentTag) {
        let duration = TimeInterval(selectedSessionLength * 60)
        let endsAt = Date().addingTimeInterval(duration)
        state = .active(endsAt: endsAt)

        // Save session end to UserDefaults
        defaults.set(endsAt, forKey: "sessionEndsAt")
        defaults.set(selectedSessionLength, forKey: "selectedSessionLength")

        // Log the completed rite
        JournalManager.shared.logRite(intent: intentTag, outcome: .completed, riteType: store.selectedRiteType)

        // Lift the block (session is active)
        store.sessionActive = true

        // Increment rites count for today
        let currentRites = defaults.integer(forKey: "ritesToday")
        defaults.set(currentRites + 1, forKey: "ritesToday")

        // Start Live Activity
        LiveActivityManager.shared.startSession(endsAt: endsAt)

        // Schedule timer to end the session
        scheduleTimer(endsAt: endsAt)
    }

    private func scheduleTimer(endsAt: Date) {
        sessionTimer?.invalidate()
        let duration = endsAt.timeIntervalSince(Date())
        sessionTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.endSession()
            }
        }
    }

    public func abandonRitual(intentTag: IntentTag) {
        state = .idle
        JournalManager.shared.logRite(intent: intentTag, outcome: .abandoned, riteType: store.selectedRiteType)
    }

    public func endSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
        state = .idle
        store.sessionActive = false
        defaults.removeObject(forKey: "sessionEndsAt")
        LiveActivityManager.shared.endSession()
        WalletManager.shared.updatePass()
    }
}
