import SwiftUI

struct RitualGateView: View {
    @StateObject private var session = SessionManager.shared
    @State private var intentTag: IntentTag? = nil
    @State private var showRite = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color(red: 0.08, green: 0.18, blue: 0.12)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                // Wordmark
                Text("◈")
                    .font(.system(size: 60, weight: .ultraLight))
                    .foregroundStyle(.white.opacity(0.8))

                Text("Why are you picking up\nyour phone?")
                    .font(.ritualHeadline(24))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.85))

                // Intent tags picker
                IntentTagPickerView(selected: $intentTag)
                    .padding(.top, 10)

                Spacer()

                if let selectedIntent = intentTag {
                    Button("Begin ritual →") {
                        showRite = true
                        session.selectedIntent = selectedIntent
                        session.startRitual()
                    }
                    .buttonStyle(RitePrimaryButtonStyle())
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Button("Not now") {
                    session.abandonRitual(intentTag: intentTag ?? .boredom)
                    dismiss()
                }
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.4))
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 32)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: intentTag)
        }
        .interactiveDismissDisabled(true) // require conscious choice
        .sheet(isPresented: $showRite) {
            ActiveRiteView(intentTag: intentTag ?? .boredom)
        }
    }
}

struct IntentTagPickerView: View {
    @Binding var selected: IntentTag?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(IntentTag.allCases) { tag in
                Button(action: {
                    selected = (selected == tag) ? nil : tag
                }) {
                    HStack(spacing: 8) {
                        Text(tag.emoji)
                            .font(.title3)
                        Text(tag.rawValue)
                            .font(.riteLabel(14, weight: .medium))
                            .foregroundStyle(selected == tag ? Color.white : Color.riteOffWhite)
                    }
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(selected == tag ? Color.riteSuccess : Color.riteSurface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(selected == tag ? Color.riteSuccess : Color.riteSage, lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}
