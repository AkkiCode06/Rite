import WidgetKit
import SwiftUI

public struct RiteWidgetEntry: TimelineEntry {
    public let date: Date
    public let streakDays: Int
    public let ritesToday: Int
    public let sessionActive: Bool

    public init(date: Date, streakDays: Int, ritesToday: Int, sessionActive: Bool) {
        self.date = date
        self.streakDays = streakDays
        self.ritesToday = ritesToday
        self.sessionActive = sessionActive
    }
}

public struct RiteWidgetProvider: TimelineProvider {
    public func placeholder(in context: Context) -> RiteWidgetEntry {
        RiteWidgetEntry(date: Date(), streakDays: 7, ritesToday: 3, sessionActive: false)
    }

    public func getSnapshot(in context: Context, completion: @escaping (RiteWidgetEntry) -> Void) {
        completion(currentEntry())
    }

    public func getTimeline(in context: Context, completion: @escaping (Timeline<RiteWidgetEntry>) -> Void) {
        let entry = currentEntry()
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }

    private func currentEntry() -> RiteWidgetEntry {
        let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
        return RiteWidgetEntry(
            date: Date(),
            streakDays: defaults.integer(forKey: "streakDays"),
            ritesToday: defaults.integer(forKey: "ritesToday"),
            sessionActive: defaults.bool(forKey: "sessionActive")
        )
    }
}

public struct RiteSmallWidget: View {
    let entry: RiteWidgetEntry

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("◈ Rite")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(entry.streakDays)")
                .font(.largeTitle)
                .fontWeight(.thin)
            Text("day streak 🔥")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("\(entry.ritesToday) rites today")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding()
        .containerBackground(for: .widget) {
            Color(red: 0.08, green: 0.18, blue: 0.12)
        }
    }
}

@main
struct RiteWidgetBundle: WidgetBundle {
    var body: some Widget {
        RiteWidget()
    }
}

struct RiteWidget: Widget {
    let kind: String = "RiteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RiteWidgetProvider()) { entry in
            RiteSmallWidget(entry: entry)
        }
        .configurationDisplayName("Rite Tracker")
        .description("Keep track of your daily rites and focus streak.")
        .supportedFamilies([.systemSmall])
    }
}
