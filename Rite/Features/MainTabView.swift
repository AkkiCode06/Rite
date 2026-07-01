//
//  MainTabView.swift
//  Rite — 3-tab navigation shell
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState
    @State private var appeared = false

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Today", systemImage: "diamond.fill")
                }
                .tag(0)
            
            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(1)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .tint(Color.riteAmber)
        .toolbarBackground(Color.riteForest, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { appeared = true }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AppState())
}
