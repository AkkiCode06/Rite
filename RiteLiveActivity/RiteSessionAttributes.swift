import Foundation
import ActivityKit

public struct RiteSessionAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var endsAt: Date
        public var ritesToday: Int
        public var streakDays: Int

        public init(endsAt: Date, ritesToday: Int, streakDays: Int) {
            self.endsAt = endsAt
            self.ritesToday = ritesToday
            self.streakDays = streakDays
        }
    }

    public init() {}
}
