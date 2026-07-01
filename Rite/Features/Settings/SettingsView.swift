import SwiftUI
import FamilyControls

struct SettingsView: View {
    @EnvironmentObject var store: RiteStore
    @EnvironmentObject var session: SessionManager
    
    @State private var showPicker = false
    
    @State private var startHour = 9
    @State private var startMinute = 0
    @State private var endHour = 17
    @State private var endMinute = 0
    @State private var autoBlock = true
    
    @State private var ritePlusUnlocked = false

    var body: some View {
        ZStack {
            LinearGradient.riteBackground
                .ignoresSafeArea()
            
            Form {
                // Section 1: FamilyControls Picker
                Section("Blocked Apps") {
                    Button("Customize Blocked Apps") {
                        showPicker = true
                    }
                    .font(.riteLabel(16, weight: .semibold))
                    .foregroundStyle(Color.riteSuccess)
                    .familyActivityPicker(
                        isPresented: $showPicker,
                        selection: $store.blockedSelection
                    )
                    
                    let appCount = store.blockedSelection.applicationTokens.count
                    let catCount = store.blockedSelection.categoryTokens.count
                    if appCount > 0 || catCount > 0 {
                        Text("\(appCount) apps · \(catCount) categories selected")
                            .font(.caption)
                            .foregroundStyle(Color.riteMuted)
                    } else {
                        Text("Default: Social, Entertainment, Games")
                            .font(.caption)
                            .foregroundStyle(Color.riteMuted)
                    }
                }
                .listRowBackground(Color.riteSurface)

                // Section 2: Session Length
                Section("Session Length") {
                    Picker("Default Session", selection: $session.selectedSessionLength) {
                        Text("10 min").tag(10)
                        Text("20 min").tag(20)
                        Text("30 min").tag(30)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: session.selectedSessionLength) { oldValue, newValue in
                        let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
                        defaults.set(newValue, forKey: "selectedSessionLength")
                    }
                }
                .listRowBackground(Color.riteSurface)

                // Section 3: Rite Types List
                Section("Active Ritual") {
                    ForEach(RiteType.allCases) { type in
                        Button(action: {
                            store.selectedRiteType = type
                        }) {
                            HStack {
                                Image(systemName: type.systemImage)
                                    .font(.title3)
                                    .foregroundStyle(store.selectedRiteType == type ? Color.riteSuccess : Color.riteMuted)
                                    .frame(width: 30)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(type.rawValue)
                                        .font(.riteLabel(15, weight: .semibold))
                                        .foregroundStyle(Color.riteOffWhite)
                                    Text(type.description)
                                        .font(.riteLabel(11))
                                        .foregroundStyle(Color.riteMuted)
                                }
                                
                                Spacer()
                                
                                if store.selectedRiteType == type {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.riteSuccess)
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .listRowBackground(Color.riteSurface)

                // Section 4: Focus Schedule Picker
                Section("Focus Hours Schedule") {
                    DatePicker("Start Time", selection: Binding(get: {
                        var comps = DateComponents()
                        comps.hour = startHour
                        comps.minute = startMinute
                        return Calendar.current.date(from: comps) ?? Date()
                    }, set: { date in
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                        startHour = comps.hour ?? 9
                        startMinute = comps.minute ?? 0
                    }), displayedComponents: .hourAndMinute)
                    .colorScheme(.dark)
                    
                    DatePicker("End Time", selection: Binding(get: {
                        var comps = DateComponents()
                        comps.hour = endHour
                        comps.minute = endMinute
                        return Calendar.current.date(from: comps) ?? Date()
                    }, set: { date in
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                        endHour = comps.hour ?? 17
                        endMinute = comps.minute ?? 0
                    }), displayedComponents: .hourAndMinute)
                    .colorScheme(.dark)
                    
                    Toggle("Auto-block on Schedule", isOn: $autoBlock)
                        .tint(Color.riteSuccess)
                    
                    Button("Save & Update Schedule") {
                        FocusScheduleManager.shared.setSchedule(startHour: startHour, startMinute: startMinute, endHour: endHour, endMinute: endMinute, autoBlock: autoBlock)
                    }
                    .font(.riteLabel(15, weight: .bold))
                    .foregroundStyle(Color.riteSuccess)
                }
                .listRowBackground(Color.riteSurface)

                // Section 5: Rite+ Monetization Paywall
                Section("Rite+ Premium") {
                    if ritePlusUnlocked {
                        HStack {
                            Image(systemName: "sparkles")
                                .foregroundStyle(Color.riteGold)
                            Text("Rite+ Unlocked")
                                .font(.riteLabel(15, weight: .bold))
                                .foregroundStyle(Color.riteGold)
                            Spacer()
                        }
                    } else {
                        Button(action: {
                            let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
                            defaults.set(true, forKey: "ritePlusUnlocked")
                            withAnimation {
                                ritePlusUnlocked = true
                            }
                        }) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Image(systemName: "sparkles")
                                        .foregroundStyle(Color.riteGold)
                                    Text("Upgrade to Rite+ Lifetime")
                                        .font(.riteLabel(15, weight: .bold))
                                        .foregroundStyle(Color.riteGold)
                                }
                                Text("Unlock Widget, Habit Maps, and multi-profile rites.")
                                    .font(.caption2)
                                    .foregroundStyle(Color.riteMuted)
                            }
                        }
                    }
                }
                .listRowBackground(Color.riteSurface)
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Settings")
        }
        .onAppear {
            let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
            startHour = defaults.integer(forKey: "focusStartHour")
            startMinute = defaults.integer(forKey: "focusStartMinute")
            endHour = defaults.integer(forKey: "focusEndHour")
            endMinute = defaults.integer(forKey: "focusEndMinute")
            if defaults.value(forKey: "focusEndHour") == nil {
                // Default fallback
                startHour = 9
                startMinute = 0
                endHour = 17
                endMinute = 0
            }
            autoBlock = defaults.bool(forKey: "autoBlockOnSchedule")
            if defaults.value(forKey: "autoBlockOnSchedule") == nil {
                autoBlock = true
            }
            ritePlusUnlocked = defaults.bool(forKey: "ritePlusUnlocked")
        }
    }
}
