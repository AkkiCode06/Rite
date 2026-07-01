import SwiftUI
import FamilyControls
import ManagedSettings

public class RiteStore: ObservableObject {
    public static let shared = RiteStore()
    private let defaults = UserDefaults(suiteName: "group.com.rite.shared")!

    @Published public var blockedSelection: FamilyActivitySelection = .init() {
        didSet {
            saveSelection()
            applyBlock()
        }
    }

    @Published public var sessionActive: Bool = false {
        didSet {
            defaults.set(sessionActive, forKey: "sessionActive")
            sessionActive ? liftBlock() : applyBlock()
        }
    }

    @Published public var selectedRiteType: RiteType = .breath {
        didSet {
            defaults.set(selectedRiteType.rawValue, forKey: "selectedRiteType")
        }
    }

    public init() {
        loadSelection()
        if sessionActive {
            liftBlock()
        } else {
            applyBlock()
        }
    }

    private func saveSelection() {
        if let encoded = try? JSONEncoder().encode(blockedSelection) {
            defaults.set(encoded, forKey: "blockedSelection")
        }
    }

    public func loadSelection() {
        if let data = defaults.data(forKey: "blockedSelection"),
           let decoded = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            blockedSelection = decoded
        }
        
        if let riteRaw = defaults.string(forKey: "selectedRiteType"),
           let rite = RiteType(rawValue: riteRaw) {
            selectedRiteType = rite
        }
        
        sessionActive = defaults.bool(forKey: "sessionActive")
    }

    // Check if current time is within scheduled focus hours
    public func isWithinFocusHours() -> Bool {
        let autoBlock = defaults.value(forKey: "autoBlockOnSchedule") as? Bool ?? true
        guard autoBlock else { return false }
        
        let startHour = defaults.value(forKey: "focusStartHour") as? Int ?? 9
        let startMinute = defaults.value(forKey: "focusStartMinute") as? Int ?? 0
        let endHour = defaults.value(forKey: "focusEndHour") as? Int ?? 17
        let endMinute = defaults.value(forKey: "focusEndMinute") as? Int ?? 0
        
        let now = Date()
        let calendar = Calendar.current
        
        var startComponents = calendar.dateComponents([.year, .month, .day], from: now)
        startComponents.hour = startHour
        startComponents.minute = startMinute
        startComponents.second = 0
        
        var endComponents = calendar.dateComponents([.year, .month, .day], from: now)
        endComponents.hour = endHour
        endComponents.minute = endMinute
        endComponents.second = 0
        
        guard let startDate = calendar.date(from: startComponents),
              var endDate = calendar.date(from: endComponents) else {
            return false
        }
        
        // Handle overnight schedules
        if endDate <= startDate {
            if now >= startDate {
                endDate = calendar.date(byAdding: .day, value: 1, to: endDate) ?? endDate
            } else {
                startComponents = calendar.dateComponents([.year, .month, .day], from: calendar.date(byAdding: .day, value: -1, to: now)!)
                startComponents.hour = startHour
                startComponents.minute = startMinute
                startComponents.second = 0
                if let prevStart = calendar.date(from: startComponents) {
                    return now >= prevStart && now <= endDate
                }
            }
        }
        
        return now >= startDate && now <= endDate
    }

    // Apply ManagedSettings block (when not in an active focus session and during focus hours)
    public func applyBlock() {
        guard !sessionActive && isWithinFocusHours() else {
            liftBlock()
            return
        }
        
        let store = ManagedSettingsStore()
        store.shield.applications = blockedSelection.applicationTokens.isEmpty ? nil : blockedSelection.applicationTokens
        store.shield.applicationCategories = blockedSelection.categoryTokens.isEmpty ? nil : .specific(blockedSelection.categoryTokens)
        store.shield.webDomainCategories = blockedSelection.categoryTokens.isEmpty ? nil : .specific(blockedSelection.categoryTokens)
    }

    // Lift the block (when focus session is active/unlocked or outside focus hours)
    public func liftBlock() {
        let store = ManagedSettingsStore()
        store.clearAllSettings()
    }
}
