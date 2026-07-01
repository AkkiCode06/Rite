//
//  BodyDoubleView.swift
//  Rite — Reflection: "What are you opening this for?"
//

import SwiftUI

struct BodyDoubleView: View {
    var onComplete: (String) -> Void

    @State private var response = ""
    @State private var appeared = false
    @FocusState private var isFocused: Bool

    private var isValid: Bool {
        response.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10
    }

    var body: some View {
        VStack(spacing: 0) {
            // Headline
            VStack(spacing: 8) {
                Text("Body Double")
                    .ritualHeadline(size: 32)
                Text("Answer honestly. No one else sees this.")
                    .riteLabel(size: 15, color: .riteMuted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 36)
            .opacity(appeared ? 1 : 0)

            // Prompt card
            VStack(alignment: .leading, spacing: 20) {
                Text("\"What are you opening\nyour phone for?\"")
                    .ritualBody(size: 20, color: .riteOffWhite)
                    .padding(.bottom, 4)

                ZStack(alignment: .topLeading) {
                    if response.isEmpty {
                        Text("Type your reason here...")
                            .riteLabel(size: 16, color: .riteFaint)
                            .padding(.top, 2)
                    }
                    TextEditor(text: $response)
                        .foregroundStyle(Color.riteOffWhite)
                        .font(.ritualBody(16))
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 100, maxHeight: 160)
                        .focused($isFocused)
                        .tint(Color.riteAmber)
                }

                Divider()
                    .background(isValid ? Color.riteAmber.opacity(0.6) : Color.riteFaint)
                    .animation(.riteReveal, value: isValid)

                HStack {
                    Text(isValid ? "That's enough." : "A few more words...")
                        .riteLabel(size: 12, color: isValid ? .riteAmber : .riteFaint)
                        .animation(.riteReveal, value: isValid)
                    Spacer()
                    Text("\(response.count)")
                        .riteLabel(size: 12, color: .riteFaint)
                }
            }
            .padding(24)
            .riteCard(cornerRadius: 20)
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
            .opacity(appeared ? 1 : 0)
            .animation(.riteReveal.delay(0.15), value: appeared)

            // Submit
            Button(action: { onComplete(response) }) {
                Text("That's my reason")
                    .font(.riteLabel(16, weight: .semibold))
                    .foregroundStyle(Color.riteForest)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Capsule().fill(isValid ? LinearGradient.riteAmberGlow : LinearGradient(colors: [Color.riteMuted], startPoint: .leading, endPoint: .trailing)))
            }
            .disabled(!isValid)
            .padding(.horizontal, 32)
            .opacity(appeared ? 1 : 0)
            .animation(.riteReveal.delay(0.2), value: appeared)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { appeared = true }
            isFocused = true
        }
    }
}

#Preview {
    ZStack {
        Color.riteForest.ignoresSafeArea()
        BodyDoubleView(onComplete: { _ in })
    }
}
