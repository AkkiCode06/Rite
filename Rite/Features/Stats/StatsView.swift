import SwiftUI
import SwiftData

struct StatsView: View {
    @Query(sort: \RiteEntry.timestamp, order: .reverse) var entries: [RiteEntry]
    
    var completedEntries: [RiteEntry] {
        entries.filter { $0.outcome == "completed" }
    }
    
    var abandonedEntries: [RiteEntry] {
        entries.filter { $0.outcome == "abandoned" }
    }

    var body: some View {
        ZStack {
            LinearGradient.riteBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Headline
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ritual History")
                                .font(.system(size: 28, weight: .thin, design: .serif))
                                .foregroundStyle(Color.riteOffWhite)
                            Text("Journal of your mindful decisions")
                                .riteLabel(size: 14, color: .riteMuted)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)

                    // Stats breakdown cards
                    HStack(spacing: 16) {
                        VStack(alignment: .leading) {
                            Text("Completed")
                                .riteLabel(size: 11, color: .riteMuted)
                            Spacer()
                            Text("\(completedEntries.count)")
                                .font(.riteCounter(28))
                                .foregroundStyle(Color.riteSuccess)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 80)
                        .riteCard()
                        
                        VStack(alignment: .leading) {
                            Text("Abandoned")
                                .riteLabel(size: 11, color: .riteMuted)
                            Spacer()
                            Text("\(abandonedEntries.count)")
                                .font(.riteCounter(28))
                                .foregroundStyle(Color.riteWarning)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 80)
                        .riteCard()
                    }
                    .padding(.horizontal, 24)

                    // Breakdown Chart/Summary (Intent tags)
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Intent Tags Breakdown")
                            .font(.ritualHeadline(18))
                            .foregroundStyle(Color.riteOffWhite)
                        
                        let breakdown = computeIntentBreakdown()
                        if breakdown.isEmpty {
                            Text("No ritual data logged yet.")
                                .riteLabel(size: 14, color: .riteMuted)
                                .padding(.vertical, 8)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(breakdown.keys.sorted(by: { breakdown[$0]! > breakdown[$1]! }), id: \.self) { key in
                                    let count = breakdown[key]!
                                    let percent = Double(count) / Double(completedEntries.count + abandonedEntries.count)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(key)
                                                .font(.riteLabel(14, weight: .medium))
                                                .foregroundStyle(Color.riteOffWhite)
                                            Spacer()
                                            Text("\(count) times")
                                                .font(.caption2)
                                                .foregroundStyle(Color.riteMuted)
                                        }
                                        GeometryReader { geo in
                                            Capsule()
                                                .fill(Color.riteSage)
                                                .frame(height: 6)
                                                .overlay(
                                                    HStack {
                                                        Capsule()
                                                            .fill(Color.riteAmber)
                                                            .frame(width: geo.size.width * CGFloat(percent))
                                                        Spacer(minLength: 0)
                                                    }
                                                )
                                        }
                                        .frame(height: 6)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                    .riteCard()
                    .padding(.horizontal, 24)

                    // Daily Journal List
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Journal Logs")
                            .font(.ritualHeadline(18))
                            .foregroundStyle(Color.riteOffWhite)
                        
                        if entries.isEmpty {
                            Text("Your logs will appear here once you start using the app.")
                                .font(.ritualBody(14))
                                .foregroundStyle(Color.riteMuted)
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 20)
                                .frame(maxWidth: .infinity)
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(entries) { entry in
                                    HStack(spacing: 12) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack(spacing: 6) {
                                                let emoji = IntentTag(rawValue: entry.intentTag)?.emoji ?? "◈"
                                                Text("\(emoji) \(entry.intentTag)")
                                                    .font(.riteLabel(14, weight: .bold))
                                                    .foregroundStyle(Color.riteOffWhite)
                                                
                                                Text("·")
                                                    .foregroundStyle(Color.riteMuted)
                                                
                                                Text(entry.riteType)
                                                    .font(.riteLabel(11))
                                                    .foregroundStyle(Color.riteMuted)
                                            }
                                            
                                            Text(formatDate(entry.timestamp))
                                                .font(.caption2)
                                                .foregroundStyle(Color.riteFaint)
                                        }
                                        
                                        Spacer()
                                        
                                        if entry.outcome == "completed" {
                                            Text("\(entry.sessionDuration)m unlock")
                                                .font(.riteLabel(11, weight: .semibold))
                                                .foregroundStyle(Color.riteSuccess)
                                                .padding(.vertical, 4)
                                                .padding(.horizontal, 8)
                                                .background(
                                                    Capsule().fill(Color.riteSuccess.opacity(0.12))
                                                )
                                        } else {
                                            Text("abandoned")
                                                .font(.riteLabel(11, weight: .semibold))
                                                .foregroundStyle(Color.riteWarning)
                                                .padding(.vertical, 4)
                                                .padding(.horizontal, 8)
                                                .background(
                                                    Capsule().fill(Color.riteWarning.opacity(0.12))
                                                )
                                        }
                                    }
                                    .padding()
                                    .riteCard()
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                }
            }
        }
    }
    
    private func computeIntentBreakdown() -> [String: Int] {
        var breakdown: [String: Int] = [:]
        for entry in entries {
            breakdown[entry.intentTag, default: 0] += 1
        }
        return breakdown
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
