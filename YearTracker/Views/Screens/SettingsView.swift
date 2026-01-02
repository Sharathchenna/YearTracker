//
//  SettingsView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("SETTINGS")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .tracking(6)
                            .foregroundColor(.white.opacity(0.9))
                        
                        Text("Customize Your Experience")
                            .font(.system(size: 16, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.top, 24)
                    
                    // Settings sections
                    VStack(spacing: 16) {
                        SettingsSection(title: "APPEARANCE") {
                            SettingsRow(icon: "circle.lefthalf.filled", title: "Theme", value: "Dark")
                            SettingsRow(icon: "textformat.size", title: "Grid Size", value: "Default")
                        }
                        
                        SettingsSection(title: "NOTIFICATIONS") {
                            SettingsRow(icon: "bell", title: "Daily Reminder", value: "Off")
                            SettingsRow(icon: "clock", title: "Reminder Time", value: "9:00 AM")
                        }
                        
                        SettingsSection(title: "ABOUT") {
                            SettingsRow(icon: "info.circle", title: "Version", value: "1.0.0")
                            SettingsRow(icon: "heart", title: "Rate App", showChevron: true)
                            SettingsRow(icon: "envelope", title: "Feedback", showChevron: true)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                        .frame(height: 120)
                }
            }
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.4))
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                content
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    var value: String? = nil
    var showChevron: Bool = false
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.white.opacity(0.5))
                .frame(width: 28)
            
            Text(title)
                .font(.system(size: 15, weight: .regular, design: .default))
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
            
            if let value = value {
                Text(value)
                    .font(.system(size: 14, weight: .regular, design: .default))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.3))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    SettingsView()
}
