//
//  CustomRiteView.swift
//  Rite — User-defined ritual prompt with a simple "I did it" button
//

import SwiftUI

struct CustomRiteView: View {
    let prompt: String
    var onComplete: () -> Void

    @State private var appeared = false
    @State private var buttonScale: CGFloat = 1.0

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Custom Rite")
                    .ritualHeadline(size: 32)
                Text("Your personal checkpoint.")
                    .riteLabel(size: 15, color: .riteMuted)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)

            // Prompt card
            VStack(spacing: 0) {
                Image(systemName: "sparkles")
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(Color.riteAmber.opacity(0.8))
                    .padding(.bottom, 20)

                Text(prompt)
                    .ritualBody(size: 20, color: .riteOffWhite)
                    .multilineTextAlignment(.center)
                    .lineSpacing(8)
            }
            .padding(28)
            .riteCard(cornerRadius: 24)
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
            .opacity(appeared ? 1 : 0)
            .animation(.riteReveal.delay(0.15), value: appeared)

            Button(action: {
                withAnimation(.riteComplete) { buttonScale = 0.95 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    withAnimation(.riteComplete) { buttonScale = 1.0 }
                    onComplete()
                }
            }) {
                Text("I did it")
                    .font(.riteLabel(17, weight: .semibold))
                    .foregroundStyle(Color.riteForest)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(Capsule().fill(LinearGradient.riteAmberGlow))
                    .scaleEffect(buttonScale)
            }
            .padding(.horizontal, 32)
            .opacity(appeared ? 1 : 0)
            .animation(.riteReveal.delay(0.25), value: appeared)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { appeared = true }
        }
    }
}

#Preview {
    ZStack {
        Color.riteForest.ignoresSafeArea()
        CustomRiteView(
            prompt: "Take a moment. Are you sure you need your phone right now?",
            onComplete: {}
        )
    }
}
