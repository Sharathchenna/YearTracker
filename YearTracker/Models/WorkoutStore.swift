//
//  WorkoutStore.swift
//  YearTracker
//
//  Created by Sharath Chenna on 04/01/26.
//

import Foundation
import SwiftUI
import Combine

/// Manages persistence and state for workouts
class WorkoutStore: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var weeklyTarget: Int = 4 // Default target: 4 workouts per week
    
    private let workoutsKey = "yeartracker_workouts"
    private let weeklyTargetKey = "yeartracker_weekly_target"
    
    private let calendar = Calendar.current
    
    init() {
        loadWorkouts()
        loadWeeklyTarget()
    }
    
    // MARK: - Persistence
    
    private func loadWorkouts() {
        if let data = UserDefaults.standard.data(forKey: workoutsKey) {
            if let decoded = try? JSONDecoder().decode([Workout].self, from: data) {
                workouts = decoded
            }
        }
    }
    
    private func saveWorkouts() {
        if let encoded = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(encoded, forKey: workoutsKey)
        }
    }
    
    private func loadWeeklyTarget() {
        let saved = UserDefaults.standard.integer(forKey: weeklyTargetKey)
        weeklyTarget = saved > 0 ? saved : 4
    }
    
    private func saveWeeklyTarget() {
        UserDefaults.standard.set(weeklyTarget, forKey: weeklyTargetKey)
    }
    
    // MARK: - CRUD Operations
    
    func addWorkout(_ workout: Workout) {
        workouts.append(workout)
        workouts.sort { $0.date > $1.date }
        saveWorkouts()
    }
    
    func logWorkoutToday(type: WorkoutType = .gym, duration: TimeInterval = 0, notes: String = "") {
        let workout = Workout(date: Date(), duration: duration, notes: notes, type: type)
        addWorkout(workout)
    }
    
    func updateWorkout(_ workout: Workout) {
        if let index = workouts.firstIndex(where: { $0.id == workout.id }) {
            workouts[index] = workout
            saveWorkouts()
        }
    }
    
    func deleteWorkout(_ workout: Workout) {
        workouts.removeAll { $0.id == workout.id }
        saveWorkouts()
    }
    
    func setWeeklyTarget(_ target: Int) {
        weeklyTarget = max(1, min(7, target))
        saveWeeklyTarget()
    }
    
    // MARK: - Computed Properties
    
    /// Check if user worked out today
    var didWorkoutToday: Bool {
        workouts.contains { calendar.isDateInToday($0.date) }
    }
    
    /// Today's workout if exists
    var todaysWorkout: Workout? {
        workouts.first { calendar.isDateInToday($0.date) }
    }
    
    /// Workouts this week
    var workoutsThisWeek: [Workout] {
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return workouts.filter { $0.date >= startOfWeek }
    }
    
    /// This week's progress (workouts / target)
    var weeklyProgress: Double {
        Double(workoutsThisWeek.count) / Double(weeklyTarget)
    }
    
    /// Workouts this month
    var workoutsThisMonth: [Workout] {
        let startOfMonth = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        return workouts.filter { $0.date >= startOfMonth }
    }
    
    /// Total workouts this year
    var workoutsThisYear: [Workout] {
        let startOfYear = calendar.dateInterval(of: .year, for: Date())?.start ?? Date()
        return workouts.filter { $0.date >= startOfYear }
    }
    
    /// Current streak (consecutive days with workout)
    var currentStreak: Int {
        var streak = 0
        var checkDate = Date()
        
        // If didn't workout today, start checking from yesterday
        if !didWorkoutToday {
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }
        
        while true {
            let hasWorkout = workouts.contains { calendar.isDate($0.date, inSameDayAs: checkDate) }
            if hasWorkout {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        
        return streak
    }
    
    /// Longest streak ever
    var longestStreak: Int {
        guard !workouts.isEmpty else { return 0 }
        
        let sortedDates = workouts.map { calendar.startOfDay(for: $0.date) }
            .sorted()
        
        var longest = 1
        var current = 1
        
        for i in 1..<sortedDates.count {
            let daysDiff = calendar.dateComponents([.day], from: sortedDates[i-1], to: sortedDates[i]).day ?? 0
            
            if daysDiff == 1 {
                current += 1
                longest = max(longest, current)
            } else if daysDiff > 1 {
                current = 1
            }
            // daysDiff == 0 means same day, skip
        }
        
        return longest
    }
    
    /// Days since last workout
    var daysSinceLastWorkout: Int? {
        guard let lastWorkout = workouts.first else { return nil }
        return calendar.dateComponents([.day], from: lastWorkout.date, to: Date()).day
    }
    
    /// Year consistency percentage (days worked out / days passed)
    var yearConsistency: Double {
        let startOfYear = calendar.dateInterval(of: .year, for: Date())?.start ?? Date()
        let daysPassed = calendar.dateComponents([.day], from: startOfYear, to: Date()).day ?? 1
        
        // Count unique workout days
        let uniqueDays = Set(workoutsThisYear.map { calendar.startOfDay(for: $0.date) }).count
        
        return Double(uniqueDays) / Double(max(daysPassed, 1))
    }
    
    /// Total workout time this year
    var totalDurationThisYear: TimeInterval {
        workoutsThisYear.reduce(0) { $0 + $1.duration }
    }
    
    /// Get workouts for a specific week (for week grid display)
    func workoutsForWeek(containing date: Date) -> [Date: Workout] {
        guard let weekInterval = calendar.dateInterval(of: .weekOfYear, for: date) else { return [:] }
        
        var result: [Date: Workout] = [:]
        for workout in workouts {
            if workout.date >= weekInterval.start && workout.date < weekInterval.end {
                let day = calendar.startOfDay(for: workout.date)
                result[day] = workout
            }
        }
        return result
    }
    
    /// Get workout dates for the current month (for month grid)
    func workoutDatesForMonth(_ date: Date) -> Set<Date> {
        guard let monthInterval = calendar.dateInterval(of: .month, for: date) else { return [] }
        
        let monthWorkouts = workouts.filter {
            $0.date >= monthInterval.start && $0.date < monthInterval.end
        }
        
        return Set(monthWorkouts.map { calendar.startOfDay(for: $0.date) })
    }
}
