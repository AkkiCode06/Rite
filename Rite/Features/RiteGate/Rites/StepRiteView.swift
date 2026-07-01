//
//  StepRiteView.swift
//  Rite — Walk 20 steps to unlock
//  Simulator: auto-simulates 1 step every 300ms
//

import SwiftUI

struct StepRiteView: View {
    var onComplete: () -> Void

    private let target = 20
    @StateObject private var motionManager = MotionRiteManager.shared
    @State private var appeared = false

    private var progress: Double {
        min(Double(motionManager.stepCount) / Double(target), 1.0)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Headline
            VStack(spacing: 8) {
                Text("Step Rite")
                    .ritualHeadline(size: 32)
                Text("Walk \(target) steps before the gate opens.")
                    .riteLabel(size: 15, color: .riteMuted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)

            // Step count arc
            ZStack {
                Circle()
                    .stroke(Color.riteSurface, lineWidth: 12)
                    .frame(width: 180, height: 180)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient.riteAmberGlow,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 180, height: 180)
                    .animation(.riteComplete, value: motionManager.stepCount)

                VStack(spacing: 4) {
                    Text("\(motionManager.stepCount)")
                        .font(.riteCounter(44))
                        .foregroundStyle(Color.riteAmber)
                        .contentTransition(.numericText())
                    Text("of \(target) steps")
                        .riteLabel(size: 12, color: .riteMuted)
                }
            }
            .padding(.bottom, 36)
            .opacity(appeared ? 1 : 0)

            // Walking animation
            HStack(spacing: 4) {
                ForEach(0..<5, id: \.self) { i in
                    Circle()
                        .fill(i < Int(progress * 5) ? Color.riteAmber : Color.riteSurface)
                        .frame(width: 8, height: 8)
                        .animation(.riteComplete.delay(Double(i) * 0.05), value: motionManager.stepCount)
                }
            }
            .opacity(appeared ? 1 : 0)
            .padding(.bottom, 16)

            Text(motionManager.stepCount == 0 ? "Start walking..." : motionManager.stepCount < target ? "Keep going!" : "")
                .ritualBody(size: 18, color: .riteMuted)
                .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { appeared = true }
            motionManager.startStepMonitoring(targetSteps: target) {
                onComplete()
            }
        }
        .onDisappear {
            motionManager.stopMonitoring()
        }
    }
}

#Preview {
    ZStack {
        Color.riteForest.ignoresSafeArea()
        StepRiteView(onComplete: {})
    }
}
