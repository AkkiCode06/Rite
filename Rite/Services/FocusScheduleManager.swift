import Foundation
import DeviceActivity
import ManagedSettings

public class FocusScheduleManager {
    public static let shared = FocusScheduleManager()
    private let center = DeviceActivityCenter()
    private let activityName = DeviceActivityName("com.rite.focushours")
    private let defaults = UserDefaults(suiteName: "group.com.rite.shared")!

    private init() {}

    public func setSchedule(startHour: Int, startMinute: Int, endHour: Int, endMinute: Int, autoBlock: Bool) {
        // Save to shared defaults for extension access
        defaults.set(startHour, forKey: "focusStartHour")
        defaults.set(startMinute, forKey: "focusStartMinute")
        defaults.set(endHour, forKey: "focusEndHour")
        defaults.set(endMinute, forKey: "focusEndMinute")
        defaults.set(autoBlock, forKey: "autoBlockOnSchedule")

        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: startHour, minute: startMinute),
            intervalEnd: DateComponents(hour: endHour, minute: endMinute),
            repeats: true
        )
        
        do {
            try center.startMonitoring(activityName, during: schedule)
            print("DeviceActivity schedule started successfully: \(startHour):\(startMinute) to \(endHour):\(endMinute)")
        } catch {
            print("DeviceActivity schedule error: \(error)")
        }
    }

    public func stopSchedule() {
        center.stopMonitoring([activityName])
        defaults.set(false, forKey: "autoBlockOnSchedule")
        print("DeviceActivity schedule stopped monitoring")
    }
}
