//
//  GymView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 04/01/26.
//

import SwiftUI

struct GymView: View {
    @StateObject private var store = WorkoutStore()
    @State private var showingLogWorkout = false
    @State private var showingSettings = false
    
    private let calendar = Calendar.current
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Header
                    headerSection
                    
                    // Today's Status Card
                    todayStatusCard
                    
                    // Weekly Progress
                    weeklyProgressSection
                    
                    // Month Grid
                    monthGridSection
                    
                    // Stats Section
                    statsSection
                    
                    // Recent Workouts
                    if !store.workouts.isEmpty {
                        recentWorkoutsSection
                    }
                    
                    Spacer()
                        .frame(height: 120)
                }
                .padding(.horizontal, 20)
            }
        }
        .sheet(isPresented: $showingLogWorkout) {
            LogWorkoutSheet(store: store)
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("GYM")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(6)
                .foregroundColor(.white.opacity(0.9))
            
            Text("Track Your Training")
                .font(.system(size: 16, weight: .light, design: .default))
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(.top, 24)
    }
    
    // MARK: - Today's Status
    private var todayStatusCard: some View {
        VStack(spacing: 20) {
            if store.didWorkoutToday {
                // Worked out today
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.15))
                            .frame(width: 72, height: 72)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.green.opacity(0.9))
                    }
                    
                    Text("COMPLETE")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(2)
                        .foregroundColor(.green.opacity(0.8))
                    
                    if let workout = store.todaysWorkout {
                        HStack(spacing: 16) {
                            Label(workout.type.rawValue, systemImage: workout.type.icon)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                            
                            if workout.duration > 0 {
                                Label(workout.formattedDuration, systemImage: "clock")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                    }
                }
                .padding(.vertical, 12)
            } else {
                // Not worked out yet
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.2), lineWidth: 2)
                            .frame(width: 72, height: 72)
                        
                        Image(systemName: "dumbbell.fill")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Text("NOT YET TODAY")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(2)
                        .foregroundColor(.white.opacity(0.5))
                    
                    Button(action: { showingLogWorkout = true }) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 12, weight: .semibold))
                            Text("LOG WORKOUT")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .tracking(1)
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.95))
                        )
                    }
                }
                .padding(.vertical, 12)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.03)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Weekly Progress
    private var weeklyProgressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("THIS WEEK")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Text("\(store.workoutsThisWeek.count)/\(store.weeklyTarget)")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.9))
            }
            
            // Week day dots
            HStack(spacing: 12) {
                ForEach(weekDays(), id: \.self) { date in
                    let isToday = calendar.isDateInToday(date)
                    let hasWorkout = hasWorkout(on: date)
                    let isPast = date < calendar.startOfDay(for: Date())
                    
                    VStack(spacing: 8) {
                        Text(dayLetter(for: date))
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .foregroundColor(isToday ? .white.opacity(0.9) : .white.opacity(0.4))
                        
                        ZStack {
                            Circle()
                                .fill(dotColor(hasWorkout: hasWorkout, isToday: isToday, isPast: isPast))
                                .frame(width: 32, height: 32)
                            
                            if hasWorkout {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.black)
                            }
                        }
                        .overlay(
                            Circle()
                                .stroke(isToday ? Color.white.opacity(0.6) : Color.clear, lineWidth: 2)
                        )
                    }
                }
            }
            .frame(maxWidth: .infinity)
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [.green.opacity(0.7), .green.opacity(0.9)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(geo.size.width * min(store.weeklyProgress, 1.0), 0))
                }
            }
            .frame(height: 6)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Month Grid
    private var monthGridSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text(monthYearString())
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Text("\(store.workoutsThisMonth.count) SESSIONS")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            // Month grid
            let workoutDates = store.workoutDatesForMonth(Date())
            let daysInMonth = daysInCurrentMonth()
            let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)
            
            LazyVGrid(columns: columns, spacing: 6) {
                // Day headers
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundColor(.white.opacity(0.3))
                        .frame(height: 20)
                }
                
                // Empty cells for offset
                ForEach(0..<firstDayOffset(), id: \.self) { _ in
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 28, height: 28)
                }
                
                // Days
                ForEach(daysInMonth, id: \.self) { date in
                    let isToday = calendar.isDateInToday(date)
                    let hasWorkout = workoutDates.contains(calendar.startOfDay(for: date))
                    let day = calendar.component(.day, from: date)
                    
                    ZStack {
                        Circle()
                            .fill(hasWorkout ? Color.white.opacity(0.9) : Color.white.opacity(0.05))
                            .frame(width: 28, height: 28)
                        
                        Text("\(day)")
                            .font(.system(size: 10, weight: hasWorkout ? .semibold : .regular, design: .monospaced))
                            .foregroundColor(hasWorkout ? .black : .white.opacity(0.4))
                    }
                    .overlay(
                        Circle()
                            .stroke(isToday ? Color.white.opacity(0.6) : Color.clear, lineWidth: 1.5)
                    )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("YEAR STATS")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
            }
            
            HStack(spacing: 0) {
                StatBlock(
                    value: "\(store.workoutsThisYear.count)",
                    label: "TOTAL",
                    icon: "dumbbell.fill"
                )
                
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 1, height: 48)
                
                StatBlock(
                    value: "\(store.currentStreak)",
                    label: "STREAK",
                    icon: "flame.fill"
                )
                
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 1, height: 48)
                
                StatBlock(
                    value: "\(Int(store.yearConsistency * 100))%",
                    label: "RATE",
                    icon: "chart.line.uptrend.xyaxis"
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Recent Workouts
    private var recentWorkoutsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("RECENT")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.5))
            
            ForEach(Array(store.workouts.prefix(5))) { workout in
                WorkoutRow(workout: workout)
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func weekDays() -> [Date] {
        let today = Date()
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: today) else { return [] }
        
        var days: [Date] = []
        var current = weekInterval.start
        
        while current < weekInterval.end {
            days.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        
        return days
    }
    
    private func dayLetter(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEEE"
        return formatter.string(from: date)
    }
    
    private func hasWorkout(on date: Date) -> Bool {
        store.workouts.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    private func dotColor(hasWorkout: Bool, isToday: Bool, isPast: Bool) -> Color {
        if hasWorkout {
            return .white.opacity(0.95)
        } else if isToday {
            return .white.opacity(0.15)
        } else if isPast {
            return .white.opacity(0.08)
        } else {
            return .white.opacity(0.05)
        }
    }
    
    private func monthYearString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: Date()).uppercased()
    }
    
    private func daysInCurrentMonth() -> [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: Date()) else { return [] }
        
        var days: [Date] = []
        var current = monthInterval.start
        
        while current < monthInterval.end {
            days.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        
        return days
    }
    
    private func firstDayOffset() -> Int {
        guard let monthStart = calendar.dateInterval(of: .month, for: Date())?.start else { return 0 }
        return calendar.component(.weekday, from: monthStart) - 1
    }
}

// MARK: - Supporting Views

struct StatBlock: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.4))
            
            Text(value)
                .font(.system(size: 22, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.95))
            
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}

struct WorkoutRow: View {
    let workout: Workout
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(workout.type.color.opacity(0.2))
                    .frame(width: 36, height: 36)
                
                Image(systemName: workout.type.icon)
                    .font(.system(size: 14))
                    .foregroundColor(workout.type.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.type.rawValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                
                Text(relativeDate(workout.date))
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            Spacer()
            
            if workout.duration > 0 {
                Text(workout.formattedDuration)
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .padding(.vertical, 8)
    }
    
    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    GymView()
}
