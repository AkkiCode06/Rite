//
//  BreathRiteView.swift
//  Rite — 10-second stillness + breath ritual
//  Simulator: timer auto-completes. Device: checks accelerometer stillness.
//

import SwiftUI

struct BreathRiteView: View {
    var onComplete: () -> Void

    @StateObject private var motionManager = MotionRiteManager.shared
    @State private var breathScale: CGFloat = 1.0
    @State private var appeared = false

    enum BreathPhase { case idle, inhale, exhale, done }

    private var secondsRemaining: Int {
        Int(ceil(10.0 * (1.0 - motionManager.stillnessProgress)))
    }
    
    private var phase: BreathPhase {
        let progress = motionManager.stillnessProgress
        if progress <= 0 {
            return .idle
        } else if progress < 0.5 {
            return .inhale
        } else if progress < 0.99 {
            return .exhale
        } else {
            return .done
        }
    }

    private var phaseText: String {
        switch phase {
        case .idle:   return "Hold still"
        case .inhale: return "Breathe in..."
        case .exhale: return "Breathe out..."
        case .done:   return "Perfect."
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Headline
            VStack(spacing: 8) {
                Text("Breath Rite")
                    .ritualHeadline(size: 32)
                Text("Hold the phone still for one slow breath.")
                    .riteLabel(size: 15, color: .riteMuted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)

            // Breathing ring
            ZStack {
                // Track
                Circle()
                    .stroke(Color.riteSurface, lineWidth: 10)
                    .frame(width: 180, height: 180)

                // Progress
                Circle()
                    .trim(from: 0, to: motionManager.stillnessProgress)
                    .stroke(
                        LinearGradient.riteAmberGlow,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 180, height: 180)
                    .animation(.linear(duration: 0.1), value: motionManager.stillnessProgress)

                // Inner breathing circle
                Circle()
                    .fill(Color.riteAmber.opacity(0.15))
                    .frame(width: 100, height: 100)
                    .scaleEffect(breathScale)

                VStack(spacing: 4) {
                    Text("\(secondsRemaining)")
                        .font(.riteCounter(36))
                        .foregroundStyle(Color.riteAmber)
                    Text("sec")
                        .riteLabel(size: 12, color: .riteMuted)
                }
            }
            .opacity(appeared ? 1 : 0)
            .padding(.bottom, 36)

            // Phase label
            Text(phaseText)
                .ritualBody(size: 20, color: .riteOffWhite)
                .animation(.riteReveal, value: phaseText)
                .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { appeared = true }
            startRite()
        }
        .onDisappear {
            motionManager.stopMonitoring()
        }
        .onChange(of: phase) { oldPhase, newPhase in
            withAnimation(.easeInOut(duration: newPhase == .inhale ? 4.0 : 4.0)) {
                if newPhase == .inhale {
                    breathScale = 1.4
                } else if newPhase == .exhale {
                    breathScale = 1.0
                } else {
                    breathScale = 1.0
                }
            }
        }
    }

    private func startRite() {
        motionManager.startStillnessMonitoring(duration: 10) {
            onComplete()
        }
    }
}

#Preview {
    ZStack {
        Color.riteForest.ignoresSafeArea()
        BreathRiteView(onComplete: {})
    }
}
