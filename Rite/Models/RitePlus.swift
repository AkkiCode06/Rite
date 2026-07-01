import Foundation

public enum RitePlus {
    public static var isUnlocked: Bool {
        return UserDefaults(suiteName: "group.com.rite.shared")?.bool(forKey: "ritePlusUnlocked") ?? false
    }

    public static let features: [String] = [
        "Rite Journal + Habit Map",
        "Multiple rite profiles",
        "Premium Wallet pass design",
        "Shortcuts integration",
        "iCloud sync",
        "Lock screen widget"
    ]

    public static let productID = "com.rite.plus.lifetime"
}
