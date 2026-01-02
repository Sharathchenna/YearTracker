//
//  LockScreenView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 02/01/26.
//

import SwiftUI

struct LockScreenView: View {
    @ObservedObject var authManager: BiometricAuthManager
    @State private var showingError = false
    @State private var pulseAnimation = false
    
    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // App branding
                VStack(spacing: 16) {
                    // Animated lock icon
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 2)
                            .frame(width: 120, height: 120)
                        
                        Circle()
                            .stroke(Color.white.opacity(0.05), lineWidth: 1)
                            .frame(width: 140, height: 140)
                            .scaleEffect(pulseAnimation ? 1.1 : 1.0)
                            .opacity(pulseAnimation ? 0 : 0.5)
                        
                        Image(systemName: authManager.isAuthenticating ? "faceid" : "lock.fill")
                            .font(.system(size: 44, weight: .ultraLight))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    
                    Text("YEAR TRACKER")
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .tracking(6)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                // Unlock button
                VStack(spacing: 20) {
                    Button(action: {
                        authManager.authenticate()
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "faceid")
                                .font(.system(size: 22))
                            
                            Text("UNLOCK WITH FACE ID")
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .tracking(2)
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 18)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.95))
                        )
                    }
                    .disabled(authManager.isAuthenticating)
                    .opacity(authManager.isAuthenticating ? 0.6 : 1)
                    
                    // Error message
                    if let error = authManager.authError {
                        Text(error)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.red.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .transition(.opacity)
                    }
                    
                    // Authenticating indicator
                    if authManager.isAuthenticating {
                        HStack(spacing: 8) {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                            Text("Authenticating...")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
                
                Spacer()
                
                // Privacy note
                Text("Your data is protected with Face ID")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.white.opacity(0.3))
                    .padding(.bottom, 40)
            }
        }
        .onAppear {
            // Start pulse animation
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: false)) {
                pulseAnimation = true
            }
            
            // Auto-trigger Face ID on appear
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                authManager.authenticate()
            }
        }
    }
}

#Preview {
    LockScreenView(authManager: BiometricAuthManager())
}
