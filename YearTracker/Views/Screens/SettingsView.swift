//
//  SettingsView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI
import CoreLocation

struct SettingsView: View {
    @StateObject private var locationManager = LocationManager.shared
    @State private var showingLocationAlert = false
    @State private var gymRadius: Double = 100
    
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
                        // Gym Location Section
                        SettingsSection(title: "GYM LOCATION") {
                            // Enable/Disable Toggle
                            HStack {
                                Image(systemName: "location.fill")
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundColor(.white.opacity(0.5))
                                    .frame(width: 28)
                                
                                Text("Gym Warning")
                                    .font(.system(size: 15, weight: .regular, design: .default))
                                    .foregroundColor(.white.opacity(0.9))
                                
                                Spacer()
                                
                                Toggle("", isOn: Binding(
                                    get: { locationManager.isGymWarningEnabled },
                                    set: { locationManager.isGymWarningEnabled = $0 }
                                ))
                                .tint(.orange)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                            
                            // Set/Clear Gym Location
                            if locationManager.isGymLocationSet {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "mappin.circle.fill")
                                            .font(.system(size: 16, weight: .regular))
                                            .foregroundColor(.orange.opacity(0.8))
                                            .frame(width: 28)
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Gym Location Set")
                                                .font(.system(size: 15, weight: .regular, design: .default))
                                                .foregroundColor(.white.opacity(0.9))
                                            
                                            if !locationManager.gymAddressString.isEmpty {
                                                Text(locationManager.gymAddressString)
                                                    .font(.system(size: 12, weight: .regular))
                                                    .foregroundColor(.white.opacity(0.4))
                                            }
                                        }
                                        
                                        Spacer()
                                    }
                                    
                                    Button(action: {
                                        locationManager.clearGymLocation()
                                    }) {
                                        HStack {
                                            Image(systemName: "xmark.circle")
                                                .font(.system(size: 12))
                                            Text("Clear Location")
                                                .font(.system(size: 12, weight: .medium))
                                        }
                                        .foregroundColor(.red.opacity(0.8))
                                    }
                                    .padding(.leading, 28)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            } else {
                                Button(action: {
                                    if locationManager.authorizationStatus == .authorizedWhenInUse ||
                                       locationManager.authorizationStatus == .authorizedAlways {
                                        if locationManager.currentLocation != nil {
                                            locationManager.setGymToCurrentLocation()
                                        } else {
                                            showingLocationAlert = true
                                        }
                                    } else {
                                        locationManager.requestLocationPermission()
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "location.fill")
                                            .font(.system(size: 16, weight: .regular))
                                            .foregroundColor(.orange)
                                            .frame(width: 28)
                                        
                                        Text("Set Current Location as Gym")
                                            .font(.system(size: 15, weight: .regular, design: .default))
                                            .foregroundColor(.white.opacity(0.9))
                                        
                                        Spacer()
                                        
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 16))
                                            .foregroundColor(.orange.opacity(0.6))
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                            
                            // Radius Slider
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "circle.dashed")
                                        .font(.system(size: 16, weight: .regular))
                                        .foregroundColor(.white.opacity(0.5))
                                        .frame(width: 28)
                                    
                                    Text("Detection Radius")
                                        .font(.system(size: 15, weight: .regular, design: .default))
                                        .foregroundColor(.white.opacity(0.9))
                                    
                                    Spacer()
                                    
                                    Text("\(Int(gymRadius))m")
                                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                                        .foregroundColor(.orange.opacity(0.8))
                                }
                                
                                Slider(value: $gymRadius, in: 50...200, step: 10)
                                    .tint(.orange)
                                    .padding(.leading, 28)
                                    .onChange(of: gymRadius) { _, newValue in
                                        locationManager.gymRadius = newValue
                                    }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                        }
                        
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
        .onAppear {
            gymRadius = locationManager.gymRadius
        }
        .alert("Location Not Available", isPresented: $showingLocationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Unable to get your current location. Please make sure location services are enabled and try again.")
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
