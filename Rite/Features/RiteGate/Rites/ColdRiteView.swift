//
//  ColdRiteView.swift
//  Rite — Place face-down for 30 seconds
//  Simulator: auto-fires after 30s timer
//

import SwiftUI

struct ColdRiteView: View {
    var onComplete: () -> Void

    @StateObject private var motionManager = MotionRiteManager.shared
    @State private var appeared = false

    private var secondsRemaining: Int {
        Int(ceil(30.0 * (1.0 - motionManager.stillnessProgress)))
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Cold Rite")
                    .ritualHeadline(size: 32)
                Text("Place your phone face-down on a flat\nsurface. Leave it for 30 seconds.")
                    .riteLabel(size: 15, color: .riteMuted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)

            // Countdown ring
            ZStack {
                Circle()
                    .stroke(Color.riteSurface, lineWidth: 10)
                    .frame(width: 180, height: 180)

                Circle()
                    .trim(from: 0, to: motionManager.stillnessProgress)
                    .stroke(
                        LinearGradient(
                            colors: [Color(hue: 0.58, saturation: 0.7, brightness: 0.75), Color.riteAmber],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 180, height: 180)
                    .animation(.linear(duration: 0.1), value: motionManager.stillnessProgress)

                VStack(spacing: 4) {
                    Image(systemName: motionManager.isFaceDown ? "iphone.slash" : "iphone")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(Color.riteAmber)
                        .animation(.riteReveal, value: motionManager.isFaceDown)
                    Text("\(secondsRemaining)s")
                        .font(.riteCounter(28))
                        .foregroundStyle(Color.riteOffWhite)
                }
            }
            .padding(.bottom, 32)
            .opacity(appeared ? 1 : 0)

            Text(motionManager.isFaceDown ? "Phone is face-down ✓" : "Waiting for face-down...")
                .riteLabel(size: 14, color: motionManager.isFaceDown ? .riteAmber : .riteMuted)
                .animation(.riteReveal, value: motionManager.isFaceDown)
                .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { appeared = true }
            startRite()
        }
        .onDisappear {
            motionManager.stopMonitoring()
        }
    }

    private func startRite() {
        motionManager.startStillnessMonitoring(duration: 30, requireFaceDown: true) {
            onComplete()
        }
    }
}

#Preview {
    ZStack {
        Color.riteForest.ignoresSafeArea()
        ColdRiteView(onComplete: {})
    }
}
