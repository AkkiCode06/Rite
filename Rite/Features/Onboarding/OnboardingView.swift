import SwiftUI
import FamilyControls

struct OnboardingView: View {
    @State private var page = 0
    @EnvironmentObject var auth: AuthorizationManager
    @EnvironmentObject var store: RiteStore
    @EnvironmentObject var session: SessionManager
    
    @Binding var onboardingComplete: Bool

    var body: some View {
        ZStack {
            LinearGradient.riteBackground
                .ignoresSafeArea()
            
            AmbientBreathingBackground()
                .opacity(0.6)
            
            VStack {
                // Progress indicator at the top
                HStack(spacing: 6) {
                    ForEach(0..<5) { idx in
                        Capsule()
                            .fill(idx == page ? Color.riteSuccess : Color.riteSage.opacity(0.5))
                            .frame(height: 4)
                            .animation(.spring(), value: page)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.top, 16)

                TabView(selection: $page) {
                    OnboardingPage1(onNext: { page = 1 })
                        .tag(0)
                    
                    OnboardingPage2(selectedRite: $store.selectedRiteType, onNext: { page = 2 })
                        .tag(1)
                    
                    OnboardingPage3(selectedLength: $session.selectedSessionLength, onNext: { page = 3 })
                        .tag(2)
                    
                    OnboardingPage4(onNext: { page = 4 })
                        .tag(3)
                    
                    OnboardingPage5(onDone: {
                        // Request FamilyControls auth and finalize onboarding
                        Task {
                            await auth.requestAuthorization()
                            UserDefaults.standard.set(true, forKey: "onboardingComplete")
                            let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
                            defaults.set(true, forKey: "onboardingComplete")
                            
                            // Initialize default focus hours if not set
                            if defaults.value(forKey: "focusStartHour") == nil {
                                FocusScheduleManager.shared.setSchedule(startHour: 9, startMinute: 0, endHour: 17, endMinute: 0, autoBlock: true)
                            }
                            
                            await MainActor.run {
                                onboardingComplete = true
                            }
                        }
                    })
                    .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
    }
}

// MARK: - Welcome Screen
struct OnboardingPage1: View {
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Text("◈")
                .font(.system(size: 80, weight: .ultraLight))
                .foregroundStyle(Color.riteOffWhite.opacity(0.9))
                
            VStack(spacing: 12) {
                Text("Welcome to Rite")
                    .ritualHeadline(size: 32)
                
                Text("Replaces mindlessly opening your phone with a deliberate physical ritual.")
                    .ritualBody(size: 16)
                    .foregroundStyle(Color.riteMuted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            Spacer()
            
            Button("Begin setup", action: onNext)
                .buttonStyle(RitePrimaryButtonStyle())
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
        }
    }
}

// MARK: - Choose Ritual Screen
struct OnboardingPage2: View {
    @Binding var selectedRite: RiteType
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("Select your Ritual")
                .ritualHeadline(size: 28)
                .padding(.top, 40)
            
            Text("This is the challenge you must complete to temporarily unlock blocked apps.")
                .riteLabel(size: 14, color: .riteMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(RiteType.allCases) { type in
                        Button(action: { selectedRite = type }) {
                            HStack(spacing: 16) {
                                Image(systemName: type.systemImage)
                                    .font(.title2)
                                    .foregroundStyle(selectedRite == type ? Color.riteSuccess : Color.riteMuted)
                                    .frame(width: 32)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(type.rawValue)
                                        .font(.riteLabel(16, weight: .semibold))
                                        .foregroundStyle(Color.riteOffWhite)
                                    Text(type.description)
                                        .font(.riteLabel(12, weight: .regular))
                                        .foregroundStyle(Color.riteMuted)
                                        .multilineTextAlignment(.leading)
                                }
                                Spacer()
                                
                                Circle()
                                    .stroke(selectedRite == type ? Color.riteSuccess : Color.riteSage, lineWidth: 2)
                                    .fill(selectedRite == type ? Color.riteSuccess : Color.clear)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        Image(systemName: "checkmark")
                                            .font(.caption2)
                                            .foregroundStyle(Color.white)
                                            .opacity(selectedRite == type ? 1 : 0)
                                    )
                            }
                            .padding()
                            .riteCard()
                            .opacity(selectedRite == type ? 1.0 : 0.7)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 24)
            }
            
            Button("Continue", action: onNext)
                .buttonStyle(RitePrimaryButtonStyle())
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
        }
    }
}

// MARK: - Session Length Screen
struct OnboardingPage3: View {
    @Binding var selectedLength: Int
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Text("Session Duration")
                .ritualHeadline(size: 28)
            
            Text("Completing your ritual earns you a session token that temporarily lifts the block. How long do you need?")
                .ritualBody(size: 16)
                .foregroundStyle(Color.riteMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            HStack(spacing: 20) {
                ForEach([10, 20, 30], id: \.self) { mins in
                    Button(action: { selectedLength = mins }) {
                        VStack(spacing: 8) {
                            Text("\(mins)")
                                .font(.riteCounter(34))
                                .foregroundStyle(selectedLength == mins ? Color.riteSuccess : Color.riteOffWhite)
                            Text("min")
                                .font(.riteLabel(12))
                                .foregroundStyle(Color.riteMuted)
                        }
                        .frame(width: 80, height: 100)
                        .riteCard()
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(selectedLength == mins ? Color.riteSuccess : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal)

            Spacer()
            
            Button("Continue", action: onNext)
                .buttonStyle(RitePrimaryButtonStyle())
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
        }
    }
}

// MARK: - Apple Wallet Install Screen
struct OnboardingPage4: View {
    var onNext: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("Apple Wallet Pass")
                .ritualHeadline(size: 28)
            
            Text("Track your daily intentionality streak right on your wrist or Apple Watch with a customized Wallet Pass.")
                .ritualBody(size: 15)
                .foregroundStyle(Color.riteMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            // Pass Mockup Card
            VStack(spacing: 16) {
                HStack {
                    Text("◈ Rite Pass")
                        .font(.ritualHeadline(20))
                        .foregroundStyle(Color.white)
                    Spacer()
                    Text("Streak 🔥")
                        .riteLabel(size: 12, color: Color.riteWarning)
                }
                
                Divider()
                    .background(Color.white.opacity(0.2))
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("DAILY RITES")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.white.opacity(0.6))
                        Text("4 Completed")
                            .font(.riteLabel(16, weight: .semibold))
                            .foregroundStyle(Color.white)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("CURRENT STREAK")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.white.opacity(0.6))
                        Text("12 Days")
                            .font(.riteLabel(16, weight: .semibold))
                            .foregroundStyle(Color.white)
                    }
                }
                
                HStack {
                    Spacer()
                    Image(systemName: "barcode")
                        .font(.system(size: 40))
                        .foregroundStyle(Color.white.opacity(0.8))
                    Spacer()
                }
                .padding(.top, 8)
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(red: 0.08, green: 0.18, blue: 0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.riteSage, lineWidth: 1.5)
                    )
            )
            .shadow(radius: 12)
            .padding(.horizontal, 32)
            
            Button("Add to Apple Wallet") {
                WalletManager.shared.addDemoPass()
                onNext()
            }
            .buttonStyle(RiteSecondaryButtonStyle())
            .padding(.horizontal, 32)
            
            Spacer()
            
            Button("Skip for now", action: onNext)
                .font(.footnote)
                .foregroundStyle(Color.riteMuted)
                .padding(.bottom, 32)
        }
    }
}

// MARK: - Focus Hours & Permission Screen
struct OnboardingPage5: View {
    @State private var startHour = 9
    @State private var startMinute = 0
    @State private var endHour = 17
    @State private var endMinute = 0
    @State private var autoBlock = true

    var onDone: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("Set Focus Hours")
                .ritualHeadline(size: 28)
            
            Text("Select your typical focus hours. Screen Time limits will only apply during these times.")
                .ritualBody(size: 15)
                .foregroundStyle(Color.riteMuted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            VStack(spacing: 16) {
                HStack {
                    Text("Start Focus")
                        .font(.riteLabel(16))
                        .foregroundStyle(Color.riteOffWhite)
                    Spacer()
                    DatePicker("", selection: Binding(get: {
                        var comps = DateComponents()
                        comps.hour = startHour
                        comps.minute = startMinute
                        return Calendar.current.date(from: comps) ?? Date()
                    }, set: { date in
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                        startHour = comps.hour ?? 9
                        startMinute = comps.minute ?? 0
                    }), displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .colorScheme(.dark)
                }
                .padding()
                .riteCard()
                
                HStack {
                    Text("End Focus")
                        .font(.riteLabel(16))
                        .foregroundStyle(Color.riteOffWhite)
                    Spacer()
                    DatePicker("", selection: Binding(get: {
                        var comps = DateComponents()
                        comps.hour = endHour
                        comps.minute = endMinute
                        return Calendar.current.date(from: comps) ?? Date()
                    }, set: { date in
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                        endHour = comps.hour ?? 17
                        endMinute = comps.minute ?? 0
                    }), displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .colorScheme(.dark)
                }
                .padding()
                .riteCard()
                
                Toggle("Auto-block on Schedule", isOn: $autoBlock)
                    .font(.riteLabel(16))
                    .foregroundStyle(Color.riteOffWhite)
                    .tint(Color.riteSuccess)
                    .padding()
                    .riteCard()
            }
            .padding(.horizontal, 24)

            Spacer()
            
            Button("Grant Permission & Finish", action: {
                FocusScheduleManager.shared.setSchedule(startHour: startHour, startMinute: startMinute, endHour: endHour, endMinute: endMinute, autoBlock: autoBlock)
                onDone()
            })
            .buttonStyle(RitePrimaryButtonStyle())
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
    }
}
