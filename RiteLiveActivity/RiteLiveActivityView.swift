import SwiftUI
import WidgetKit
import ActivityKit

public struct RiteLiveActivityView: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: RiteSessionAttributes.self) { context in
            LockScreenLiveActivityView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label {
                        Text("Rite session")
                            .font(.caption2)
                    } icon: {
                        Text("◈").font(.caption)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.streakDays)🔥")
                        .font(.caption2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        ProgressView(
                            timerInterval: Date()...context.state.endsAt,
                            countsDown: true,
                            label: { EmptyView() }
                        )
                        .tint(.green)
                        Text(context.state.endsAt, style: .timer)
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            } compactLeading: {
                Text("◈").font(.caption)
            } compactTrailing: {
                Text(context.state.endsAt, style: .timer)
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(.green)
                    .frame(width: 40)
            } minimal: {
                Text("◈").font(.caption2)
            }
        }
    }
}

public struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<RiteSessionAttributes>

    public var body: some View {
        HStack(spacing: 12) {
            Text("◈")
                .font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text("Intentional session")
                    .font(.caption)
                    .fontWeight(.medium)
                ProgressView(
                    timerInterval: Date()...context.state.endsAt,
                    countsDown: true,
                    label: { EmptyView() }
                )
                .tint(.green)
            }
            Text(context.state.endsAt, style: .timer)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

@main
struct RiteLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        RiteLiveActivityView()
    }
}
