//
//  YearTrackerApp.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI

@main
struct YearTrackerApp: App {
    @StateObject private var authManager = BiometricAuthManager()
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if authManager.isUnlocked {
                    MainTabView()
                        .preferredColorScheme(.dark)
                        .transition(.opacity)
                } else {
                    LockScreenView(authManager: authManager)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: authManager.isUnlocked)
            .onChange(of: scenePhase) { oldPhase, newPhase in
                // Lock the app when going to background
                if newPhase == .background {
                    authManager.lock()
                }
            }
        }
    }
}
