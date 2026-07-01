import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: RiteStore
    @EnvironmentObject var session: SessionManager
    
    @State private var timeRemaining: TimeInterval = 0
    @State private var progress: Double = 0.0
    @State private var timerActive = false
    
    @State private var showRitualGate = false
    
    let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            LinearGradient.riteBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 28) {
                    
                    // Header / Wordmark
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("◈ Rite")
                                .font(.system(size: 28, weight: .thin, design: .serif))
                                .foregroundStyle(Color.riteOffWhite)
                            Text("Your physical focus gate")
                                .riteLabel(size: 14, color: .riteMuted)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)

                    // Focus Session Status Card
                    VStack(spacing: 24) {
                        switch session.state {
                        case .active:
                            VStack(spacing: 16) {
                                Text("Focus Session Active")
                                    .font(.ritualHeadline(20))
                                    .foregroundStyle(Color.riteOffWhite)
                                
                                SessionProgressRing(
                                    progress: progress,
                                    remainingFormatted: formatTimeRemaining(timeRemaining)
                                )
                                .frame(width: 180, height: 180)
                                .padding(.vertical, 8)
                                
                                Text("Your apps are temporarily unlocked.")
                                    .font(.riteLabel(13))
                                    .foregroundStyle(Color.riteMuted)
                                
                                Button("End Session") {
                                    session.endSession()
                                }
                                .font(.footnote)
                                .foregroundStyle(Color.riteWarning)
                                .padding(.top, 4)
                            }
                            .padding(24)
                            .riteCard()
                            
                        default:
                            VStack(spacing: 20) {
                                Image(systemName: store.selectedRiteType.systemImage)
                                    .font(.system(size: 48, weight: .ultraLight))
                                    .foregroundStyle(Color.riteMuted.opacity(0.8))
                                
                                Text("Apps are Blocked")
                                    .font(.ritualHeadline(20))
                                    .foregroundStyle(Color.riteOffWhite)
                                
                                Text("Complete a \(store.selectedRiteType.rawValue) to gain temporary access to blocked apps.")
                                    .font(.ritualBody(15))
                                    .foregroundStyle(Color.riteMuted)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 16)
                                
                                Button("Begin Focus Session") {
                                    showRitualGate = true
                                }
                                .buttonStyle(RitePrimaryButtonStyle())
                            }
                            .padding(24)
                            .riteCard()
                        }
                    }
                    .padding(.horizontal, 24)

                    // Stats Dashboard Grid
                    let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
                    let streakDays = defaults.integer(forKey: "streakDays")
                    let ritesToday = defaults.integer(forKey: "ritesToday")
                    
                    HStack(spacing: 16) {
                        // Streak
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Streak")
                                .riteLabel(size: 12, color: .riteMuted)
                            Spacer()
                            HStack(alignment: .lastTextBaseline, spacing: 4) {
                                Text("\(streakDays)")
                                    .font(.riteCounter(32))
                                    .foregroundStyle(Color.riteGold)
                                Text("days")
                                    .riteLabel(size: 12, color: .riteMuted)
                            }
                            Text("Keep it up! 🔥")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Color.riteGold.opacity(0.8))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, minHeight: 110)
                        .riteCard()
                        
                        // Rites Today
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Rites Today")
                                .riteLabel(size: 12, color: .riteMuted)
                            Spacer()
                            HStack(alignment: .lastTextBaseline, spacing: 4) {
                                Text("\(ritesToday)")
                                    .font(.riteCounter(32))
                                    .foregroundStyle(Color.riteSuccess)
                                Text("completed")
                                    .riteLabel(size: 12, color: .riteMuted)
                            }
                            Text("Mindful choice ◈")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Color.riteSuccess.opacity(0.8))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, minHeight: 110)
                        .riteCard()
                    }
                    .padding(.horizontal, 24)
                    
                    // Selected Rite Type info card
                    HStack(spacing: 16) {
                        Image(systemName: store.selectedRiteType.systemImage)
                            .font(.title2)
                            .foregroundStyle(Color.riteAmber)
                            .frame(width: 32)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Active Ritual")
                                .riteLabel(size: 12, color: .riteMuted)
                            Text(store.selectedRiteType.rawValue)
                                .font(.riteLabel(16, weight: .semibold))
                                .foregroundStyle(Color.riteOffWhite)
                        }
                        Spacer()
                        
                        Text("Change")
                            .font(.caption)
                            .foregroundStyle(Color.riteAmber)
                    }
                    .padding()
                    .riteCard()
                    .padding(.horizontal, 24)
                    .onTapGesture {
                        // Change selected tab to Settings (tab index 2)
                        store.selectedRiteType = store.selectedRiteType // Triggers redraw
                    }
                }
                .padding(.bottom, 32)
            }
        }
        .onReceive(timer) { _ in
            updateCountdown()
        }
        .sheet(isPresented: $showRitualGate) {
            RitualGateView()
        }
        .onAppear {
            updateCountdown()
        }
    }
    
    private func updateCountdown() {
        if case .active(let endsAt) = session.state {
            let totalSecs = Double(session.selectedSessionLength * 60)
            timeRemaining = endsAt.timeIntervalSince(Date())
            
            if timeRemaining <= 0 {
                session.endSession()
                progress = 0
            } else {
                progress = max(0.0, min(1.0, timeRemaining / totalSecs))
            }
        }
    }
    
    private func formatTimeRemaining(_ time: TimeInterval) -> String {
        let mins = Int(time) / 60
        let secs = Int(time) % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
