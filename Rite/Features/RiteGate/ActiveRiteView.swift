import SwiftUI

struct ActiveRiteView: View {
    let intentTag: IntentTag
    
    @StateObject private var session = SessionManager.shared
    @StateObject private var store = RiteStore.shared
    @State private var completed = false
    @Environment(\.dismiss) var dismiss

    var riteType: RiteType { store.selectedRiteType }

    var body: some View {
        ZStack {
            Color(red: 0.08, green: 0.18, blue: 0.12)
                .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                Image(systemName: riteType.systemImage)
                    .font(.system(size: 64, weight: .ultraLight))
                    .foregroundStyle(Color.riteAmber)

                VStack(spacing: 8) {
                    Text(riteType.rawValue)
                        .font(.ritualHeadline(24))
                        .foregroundStyle(Color.riteOffWhite)
                    Text(riteType.description)
                        .font(.ritualBody(16))
                        .foregroundStyle(Color.riteMuted)
                        .multilineTextAlignment(.center)
                }

                // Rite-specific UI
                riteContentView
                    .padding(.horizontal, 16)

                if completed {
                    VStack(spacing: 12) {
                        Text("Ritual completed successfully.")
                            .font(.riteLabel(14, weight: .semibold))
                            .foregroundStyle(Color.riteSuccess)
                        
                        Button("Unlock Session") {
                            session.completeRitual(intentTag: intentTag)
                            dismiss()
                        }
                        .buttonStyle(RitePrimaryButtonStyle())
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Spacer()
            }
            .padding(.horizontal, 32)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: completed)
        }
        .interactiveDismissDisabled(true)
    }

    @ViewBuilder
    var riteContentView: some View {
        if !completed {
            switch riteType {
            case .breath:
                BreathRiteView(onComplete: {
                    withAnimation { completed = true }
                })
            case .cold:
                ColdRiteView(onComplete: {
                    withAnimation { completed = true }
                })
            case .steps:
                StepRiteView(onComplete: {
                    withAnimation { completed = true }
                })
            case .qr:
                QRRiteView(onComplete: {
                    withAnimation { completed = true }
                })
            case .write:
                WriteRiteView(onComplete: { sentence in
                    withAnimation { completed = true }
                })
            case .bodyDouble:
                BodyDoubleView(onComplete: { reflection in
                    withAnimation { completed = true }
                })
            case .custom:
                CustomRiteView(
                    prompt: "Take a moment. Are you sure you need your phone right now?",
                    onComplete: {
                        withAnimation { completed = true }
                    }
                )
            }
        }
    }
}
