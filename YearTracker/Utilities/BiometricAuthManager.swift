//
//  BiometricAuthManager.swift
//  YearTracker
//
//  Created by Sharath Chenna on 02/01/26.
//

import LocalAuthentication
import SwiftUI
import Combine

/// Manages Face ID authentication for app lock
/// Uses biometrics ONLY - no passcode fallback
class BiometricAuthManager: ObservableObject {
    @Published var isUnlocked = false
    @Published var isAuthenticating = false
    @Published var authError: String? = nil
    @Published var biometricType: LABiometryType = .none
    
    private let context = LAContext()
    
    init() {
        checkBiometricType()
    }
    
    /// Check what type of biometric is available
    func checkBiometricType() {
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometricType = context.biometryType
        }
    }
    
    /// Authenticate using Face ID only (no passcode fallback)
    func authenticate() {
        let context = LAContext()
        var error: NSError?
        
        // Disable the fallback button entirely
        context.localizedFallbackTitle = ""
        
        // Check if biometrics are available
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            DispatchQueue.main.async {
                self.authError = "Face ID is not available on this device"
            }
            return
        }
        
        isAuthenticating = true
        authError = nil
        
        // Use biometrics ONLY policy (no passcode fallback)
        context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "Unlock YearTracker to access your personal data"
        ) { success, authenticationError in
            DispatchQueue.main.async {
                self.isAuthenticating = false
                
                if success {
                    withAnimation(.easeOut(duration: 0.3)) {
                        self.isUnlocked = true
                    }
                    self.authError = nil
                } else {
                    // Handle specific errors
                    if let error = authenticationError as? LAError {
                        switch error.code {
                        case .userFallback:
                            // User tapped "Enter Password" - we don't allow this
                            self.authError = "Face ID is required to unlock this app"
                        case .userCancel:
                            self.authError = "Authentication cancelled"
                        case .biometryNotAvailable:
                            self.authError = "Face ID is not available"
                        case .biometryNotEnrolled:
                            self.authError = "Face ID is not set up. Please enable it in Settings."
                        case .biometryLockout:
                            self.authError = "Face ID is locked. Please try again later."
                        default:
                            self.authError = "Face ID failed. Please try again."
                        }
                    }
                }
            }
        }
    }
    
    /// Lock the app (for when app goes to background)
    func lock() {
        withAnimation {
            isUnlocked = false
        }
    }
}
