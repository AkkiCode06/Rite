import Foundation
import SwiftData

@Model
public final class RiteEntry {
    public var timestamp: Date
    public var intentTag: String       // IntentTag.rawValue
    public var riteType: String        // RiteType.rawValue
    public var outcome: String         // "completed" | "abandoned"
    public var sessionDuration: Int    // minutes (0 if abandoned)

    public init(timestamp: Date, intentTag: IntentTag, riteType: RiteType, outcome: RiteOutcome, sessionDuration: Int = 0) {
        self.timestamp = timestamp
        self.intentTag = intentTag.rawValue
        self.riteType = riteType.rawValue
        self.outcome = outcome.rawValue
        self.sessionDuration = sessionDuration
    }
}

public enum RiteOutcome: String, Codable {
    case completed, abandoned
}
