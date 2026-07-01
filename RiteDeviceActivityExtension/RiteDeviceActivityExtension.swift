import DeviceActivity
import ManagedSettings
import FamilyControls
import Foundation

public class RiteDeviceActivityExtension: DeviceActivityMonitor {

    // Called when focus hours BEGIN
    public override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        
        let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
        let autoBlock = defaults.bool(forKey: "autoBlockOnSchedule")
        let sessionActive = defaults.bool(forKey: "sessionActive")
        
        // If we want to auto-block on schedule and the user is NOT currently in an active unlock session, apply the block
        if autoBlock && !sessionActive {
            if let data = defaults.data(forKey: "blockedSelection"),
               let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
                let store = ManagedSettingsStore()
                store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
                store.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
                store.shield.webDomainCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
            }
        }
    }

    // Called when focus hours END
    public override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        
        // Clear all shields at the end of the focus interval
        let store = ManagedSettingsStore()
        store.clearAllSettings()
    }
}
