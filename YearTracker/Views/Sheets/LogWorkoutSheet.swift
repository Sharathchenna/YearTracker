//
//  LogWorkoutSheet.swift
//  YearTracker
//
//  Created by Sharath Chenna on 04/01/26.
//

import SwiftUI

struct LogWorkoutSheet: View {
    @ObservedObject var store: WorkoutStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedType: WorkoutType = .gym
    @State private var duration: TimeInterval = 3600 // 1 hour default
    @State private var notes: String = ""
    @State private var showDurationPicker = false
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                header
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // Workout Type Selection
                        workoutTypeSection
                        
                        // Duration
                        durationSection
                        
                        // Notes
                        notesSection
                        
                        // Log Button
                        logButton
                        
                        Spacer()
                            .frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            Button("Cancel") {
                dismiss()
            }
            .font(.system(size: 16, weight: .regular))
            .foregroundColor(.white.opacity(0.6))
            
            Spacer()
            
            Text("LOG WORKOUT")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
            
            // Invisible button for balance
            Button("Cancel") {}
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.clear)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // MARK: - Workout Type
    private var workoutTypeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TYPE")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.5))
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                ForEach(WorkoutType.allCases, id: \.self) { type in
                    Button(action: { selectedType = type }) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(selectedType == type ? type.color.opacity(0.3) : Color.white.opacity(0.05))
                                    .frame(width: 48, height: 48)
                                
                                Image(systemName: type.icon)
                                    .font(.system(size: 18))
                                    .foregroundColor(selectedType == type ? type.color : .white.opacity(0.4))
                            }
                            
                            Text(type.rawValue)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(selectedType == type ? .white.opacity(0.9) : .white.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(selectedType == type ? 0.08 : 0.03))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(selectedType == type ? type.color.opacity(0.5) : Color.clear, lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    // MARK: - Duration
    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("DURATION")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.5))
            
            HStack(spacing: 16) {
                ForEach([30, 45, 60, 90], id: \.self) { minutes in
                    Button(action: { duration = TimeInterval(minutes * 60) }) {
                        Text("\(minutes)m")
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .foregroundColor(duration == TimeInterval(minutes * 60) ? .black : .white.opacity(0.7))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(duration == TimeInterval(minutes * 60) ? Color.white.opacity(0.95) : Color.white.opacity(0.05))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Custom duration stepper
            HStack {
                Text("Custom:")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button(action: { duration = max(300, duration - 300) }) { // -5 min
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Text(formatDuration(duration))
                        .font(.system(size: 18, weight: .medium, design: .monospaced))
                        .foregroundColor(.white.opacity(0.9))
                        .frame(width: 80)
                    
                    Button(action: { duration = min(7200, duration + 300) }) { // +5 min
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white.opacity(0.4))
                    }
                }
            }
            .padding(.top, 8)
        }
    }
    
    // MARK: - Notes
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("NOTES (OPTIONAL)")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.5))
            
            TextField("How was your workout?", text: $notes, axis: .vertical)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.9))
                .padding(16)
                .frame(minHeight: 80, alignment: .top)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                )
                .lineLimit(4)
        }
    }
    
    // MARK: - Log Button
    private var logButton: some View {
        Button(action: logWorkout) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 16, weight: .semibold))
                Text("LOG WORKOUT")
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .tracking(1)
            }
            .foregroundColor(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.95))
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Helper Functions
    
    private func formatDuration(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    private func logWorkout() {
        store.logWorkoutToday(type: selectedType, duration: duration, notes: notes)
        dismiss()
    }
}

#Preview {
    LogWorkoutSheet(store: WorkoutStore())
}
