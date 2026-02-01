//
//  GymWarningOverlay.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/02/26.
//

import SwiftUI

struct GymWarningOverlay: View {
    let onDismiss: () -> Void
    
    @State private var animateGlow = false
    @State private var animatePulse = false
    
    var body: some View {
        ZStack {
            // Background with animated blur
            Color.black
                .opacity(0.95)
                .ignoresSafeArea()
            
            // Subtle warning gradient
            RadialGradient(
                colors: [
                    Color.red.opacity(0.15),
                    Color.orange.opacity(0.08),
                    Color.clear
                ],
                center: .center,
                startRadius: 50,
                endRadius: 400
            )
            .ignoresSafeArea()
            .opacity(animateGlow ? 1 : 0.6)
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateGlow)
            
            VStack(spacing: 40) {
                Spacer()
                
                // Warning Icon
                ZStack {
                    // Outer pulsing ring
                    Circle()
                        .stroke(Color.red.opacity(0.3), lineWidth: 2)
                        .frame(width: 140, height: 140)
                        .scaleEffect(animatePulse ? 1.3 : 1.0)
                        .opacity(animatePulse ? 0 : 0.8)
                    
                    // Inner circle
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.red.opacity(0.3), Color.orange.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "dumbbell.fill")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                // Warning Text
                VStack(spacing: 16) {
                    Text("YOU'RE AT THE GYM")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .tracking(4)
                        .foregroundColor(.white)
                    
                    Text("Stop looking at your phone.")
                        .font(.system(size: 18, weight: .light, design: .default))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("GO LIFT.")
                        .font(.system(size: 28, weight: .heavy, design: .monospaced))
                        .tracking(6)
                        .foregroundColor(.orange)
                        .padding(.top, 8)
                }
                
                Spacer()
                
                // Dismiss Button
                VStack(spacing: 12) {
                    Button(action: onDismiss) {
                        HStack(spacing: 8) {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .semibold))
                            Text("DISMISS FOR 30 MIN")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .tracking(1)
                        }
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.1))
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                )
                        )
                    }
                    
                    Text("This message will reappear when you leave and return")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            animateGlow = true
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                animatePulse = true
            }
        }
    }
}

#Preview {
    GymWarningOverlay(onDismiss: {})
}
