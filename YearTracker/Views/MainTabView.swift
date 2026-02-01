//
//  MainTabView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI
import Combine

struct MainTabView: View {
    @State private var selectedTab = 0
    @StateObject private var locationManager = LocationManager.shared
    @State private var showGymWarning = false
    
    var body: some View {
        ZStack {
            // Full screen black background
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Tab content
                Group {
                    switch selectedTab {
                    case 0:
                        YearGridView()
                    case 1:
                        StatsView()
                    case 2:
                        GymView()
                    case 3:
                        GoalsView()
                    case 4:
                        SettingsView()
                    default:
                        YearGridView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Custom minimal tab bar
                MinimalTabBar(selectedTab: $selectedTab)
            }
            
            // Gym Warning Overlay
            if showGymWarning {
                GymWarningOverlay {
                    locationManager.dismissWarningTemporarily()
                    showGymWarning = false
                }
                .transition(.opacity)
                .zIndex(100)
            }
        }
        .onAppear {
            locationManager.startTracking()
            updateWarningState()
        }
        .onReceive(locationManager.objectWillChange) { _ in
            updateWarningState()
        }
    }
    
    private func updateWarningState() {
        withAnimation(.easeInOut(duration: 0.3)) {
            showGymWarning = locationManager.shouldShowWarning
        }
    }
}

// MARK: - Minimal Tab Bar (Matches Design Language)
struct MinimalTabBar: View {
    @Binding var selectedTab: Int
    
    private let tabs: [(icon: String, label: String)] = [
        ("circle.grid.3x3.fill", "YEAR"),
        ("chart.bar.fill", "STATS"),
        ("dumbbell.fill", "GYM"),
        ("target", "GOALS"),
        ("gearshape", "SETTINGS")
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Subtle top divider (matches your design dividers)
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(height: 1)
            
            // Tab buttons
            HStack(spacing: 0) {
                ForEach(0..<tabs.count, id: \.self) { index in
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            selectedTab = index
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: tabs[index].icon)
                                .font(.system(size: 20, weight: .regular))
                            
                            Text(tabs[index].label)
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .tracking(1)
                        }
                        .foregroundColor(selectedTab == index ? .white.opacity(0.95) : .white.opacity(0.35))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.bottom, -15) // Safe area for home indicator
        .background(Color.black)
    }
}

#Preview {
    MainTabView()
}
