import SwiftData
import Foundation

public class JournalManager: ObservableObject {
    public static let shared = JournalManager()
    private var modelContext: ModelContext?

    private init() {}

    public func configure(context: ModelContext) {
        self.modelContext = context
        // Run initial calculations on configure
        updateStreak()
        updateSharedDefaults()
    }

    public func logRite(intent: IntentTag, outcome: RiteOutcome, riteType: RiteType) {
        guard let context = modelContext else { return }
        let entry = RiteEntry(
            timestamp: Date(),
            intentTag: intent,
            riteType: riteType,
            outcome: outcome,
            sessionDuration: outcome == .completed ? SessionManager.shared.selectedSessionLength : 0
        )
        context.insert(entry)
        try? context.save()
        
        updateStreak()
        updateSharedDefaults()
    }

    public func updateStreak() {
        guard let context = modelContext else { return }
        let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
        
        // Fetch completed entries sorted descending
        let descriptor = FetchDescriptor<RiteEntry>(
            predicate: #Predicate<RiteEntry> { $0.outcome == "completed" },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        guard let entries = try? context.fetch(descriptor) else { return }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Set of days with completed rites
        let completedDays = Set(entries.map { calendar.startOfDay(for: $0.timestamp) })
        
        var streak = 0
        var checkDate = today
        
        if completedDays.contains(today) {
            while completedDays.contains(checkDate) {
                streak += 1
                guard let prevDate = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prevDate
            }
        } else if let yesterday = calendar.date(byAdding: .day, value: -1, to: today), completedDays.contains(yesterday) {
            checkDate = yesterday
            while completedDays.contains(checkDate) {
                streak += 1
                guard let prevDate = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prevDate
            }
        } else {
            streak = 0
        }
        
        defaults.set(streak, forKey: "streakDays")
    }

    public func updateSharedDefaults() {
        guard let context = modelContext else { return }
        let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let descriptor = FetchDescriptor<RiteEntry>()
        guard let allEntries = try? context.fetch(descriptor) else { return }
        
        let ritesTodayCount = allEntries.filter {
            $0.outcome == "completed" && calendar.startOfDay(for: $0.timestamp) == today
        }.count
        
        defaults.set(ritesTodayCount, forKey: "ritesToday")
        WalletManager.shared.updatePass()
    }
}
