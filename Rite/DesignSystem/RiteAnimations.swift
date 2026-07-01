//
//  RiteAnimations.swift
//  Rite — Animation constants and reusable animated modifiers
//

import SwiftUI

// MARK: - Animation presets

extension Animation {
    /// Slow, breath-paced spring — used for gate transitions
    static var riteBreath: Animation {
        .spring(response: 1.2, dampingFraction: 0.8, blendDuration: 0)
    }

    /// Smooth ease for card reveals
    static var riteReveal: Animation {
        .easeInOut(duration: 0.6)
    }

    /// Quick haptic-aligned response for completions
    static var riteComplete: Animation {
        .spring(response: 0.4, dampingFraction: 0.6, blendDuration: 0)
    }

    /// Ultra-slow ambient pulse
    static var ritePulse: Animation {
        .easeInOut(duration: 2.8).repeatForever(autoreverses: true)
    }
}

// MARK: - Ambient breathing circle

struct AmbientBreathingBackground: View {
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.08

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.riteAmber)
                .frame(width: 320, height: 320)
                .blur(radius: 80)
                .scaleEffect(scale)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
                        scale = 1.18
                        opacity = 0.14
                    }
                }

            Circle()
                .fill(Color.riteForest.opacity(0.6))
                .frame(width: 200, height: 200)
                .blur(radius: 40)
                .scaleEffect(scale * 0.9)
                .opacity(0.6)
        }
    }
}

// MARK: - Completion burst modifier

struct CompletionBurstModifier: ViewModifier {
    var triggered: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(triggered ? 1.08 : 1.0)
            .animation(.riteComplete, value: triggered)
    }
}

extension View {
    func completionBurst(triggered: Bool) -> some View {
        modifier(CompletionBurstModifier(triggered: triggered))
    }
}

// MARK: - Shimmer card background

struct RiteCard: ViewModifier {
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(LinearGradient.riteCardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.riteSage.opacity(0.5), lineWidth: 1)
                    )
            )
    }
}

extension View {
    func riteCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(RiteCard(cornerRadius: cornerRadius))
    }
}

// MARK: - Amber session progress ring

struct SessionProgressRing: View {
    var progress: Double
    var remainingFormatted: String
    var lineWidth: CGFloat = 8

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.riteSage, lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient.riteAmberGlow,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)

            VStack(spacing: 2) {
                Text(remainingFormatted)
                    .font(.riteCounter(28))
                    .foregroundStyle(Color.riteOffWhite)
                Text("remaining")
                    .riteLabel(size: 12, color: .riteMuted)
            }
        }
    }
}
