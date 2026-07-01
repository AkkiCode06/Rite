//
//  WriteRiteView.swift
//  Rite — Type one sentence: what you're about to do and why
//

import SwiftUI

struct WriteRiteView: View {
    var onComplete: (String) -> Void

    @State private var sentence = ""
    @State private var appeared = false
    @FocusState private var isFocused: Bool

    private let minChars = 10

    private var isValid: Bool {
        sentence.trimmingCharacters(in: .whitespacesAndNewlines).count >= minChars
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Write Rite")
                    .ritualHeadline(size: 32)
                Text("One sentence. What and why.")
                    .riteLabel(size: 15, color: .riteMuted)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 36)
            .opacity(appeared ? 1 : 0)

            VStack(alignment: .leading, spacing: 16) {
                Text("I'm opening my phone to...")
                    .ritualBody(size: 18, color: .riteMuted)

                ZStack(alignment: .topLeading) {
                    if sentence.isEmpty {
                        Text("...check my messages because I'm anxious.")
                            .riteLabel(size: 16, color: .riteFaint)
                            .italic()
                            .padding(.top, 2)
                    }
                    TextEditor(text: $sentence)
                        .foregroundStyle(Color.riteOffWhite)
                        .font(.ritualBody(17))
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 80, maxHeight: 120)
                        .focused($isFocused)
                        .tint(Color.riteAmber)
                }

                // Character indicator
                HStack {
                    Text(isValid ? "✓ That counts." : "Keep writing...")
                        .riteLabel(size: 13, color: isValid ? .riteAmber : .riteFaint)
                    Spacer()
                    Text("\(sentence.count) chars")
                        .riteLabel(size: 12, color: .riteFaint)
                }
            }
            .padding(22)
            .riteCard(cornerRadius: 18)
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
            .opacity(appeared ? 1 : 0)
            .animation(.riteReveal.delay(0.15), value: appeared)

            Button(action: { onComplete(sentence) }) {
                Text("That's my intention")
                    .font(.riteLabel(16, weight: .semibold))
                    .foregroundStyle(isValid ? Color.riteForest : Color.riteMuted)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        Capsule().fill(isValid ? LinearGradient.riteAmberGlow : LinearGradient(colors: [Color.riteSurface], startPoint: .leading, endPoint: .trailing))
                    )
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
        WriteRiteView(onComplete: { _ in })
    }
}
