import Foundation
import FamilyControls

public class AuthorizationManager: ObservableObject {
    @Published public var isAuthorized = false

    public init() {
        checkAuthorizationStatus()
    }

    public func checkAuthorizationStatus() {
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    public func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            await MainActor.run {
                self.isAuthorized = true
            }
        } catch {
            print("FamilyControls authorization failed: \(error)")
            await MainActor.run {
                self.isAuthorized = false
            }
        }
    }
}
