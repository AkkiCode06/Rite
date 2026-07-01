import SwiftUI
import Combine

public class AppState: ObservableObject {
    @Published public var selectedTab: Int = 0
    @Published public var showRiteGate: Bool = false
    @Published public var isOnboardingComplete: Bool = false

    private let defaults = UserDefaults(suiteName: "group.com.rite.shared")!

    public init() {
        // Look up onboarding completion status in shared group user defaults
        self.isOnboardingComplete = defaults.bool(forKey: "onboardingComplete")
    }

    public func completeOnboarding() {
        defaults.set(true, forKey: "onboardingComplete")
        isOnboardingComplete = true
    }
}
