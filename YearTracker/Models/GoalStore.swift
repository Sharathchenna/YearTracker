//
//  GoalStore.swift
//  YearTracker
//
//  Created by Sharath Chenna on 02/01/26.
//

import Foundation
import SwiftUI
import Combine

/// Manages persistence and state for goals
class GoalStore: ObservableObject {
    @Published var goals: [Goal] = []
    @Published var yearTheme: String = ""
    
    private let goalsKey = "yeartracker_goals"
    private let themeKey = "yeartracker_theme"
    
    init() {
        loadGoals()
        loadTheme()
    }
    
    // MARK: - Persistence
    
    private func loadGoals() {
        if let data = UserDefaults.standard.data(forKey: goalsKey) {
            if let decoded = try? JSONDecoder().decode([Goal].self, from: data) {
                goals = decoded
            }
        }
    }
    
    private func saveGoals() {
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
    }
    
    private func loadTheme() {
        yearTheme = UserDefaults.standard.string(forKey: themeKey) ?? ""
    }
    
    private func saveTheme() {
        UserDefaults.standard.set(yearTheme, forKey: themeKey)
    }
    
    // MARK: - CRUD Operations
    
    func addGoal(_ goal: Goal) {
        goals.append(goal)
        saveGoals()
    }
    
    func updateGoal(_ goal: Goal) {
        if let index = goals.firstIndex(where: { $0.id == goal.id }) {
            goals[index] = goal
            saveGoals()
        }
    }
    
    func deleteGoal(_ goal: Goal) {
        goals.removeAll { $0.id == goal.id }
        saveGoals()
    }
    
    func toggleMilestone(goalId: UUID, milestoneId: UUID) {
        if let goalIndex = goals.firstIndex(where: { $0.id == goalId }),
           let milestoneIndex = goals[goalIndex].milestones.firstIndex(where: { $0.id == milestoneId }) {
            goals[goalIndex].milestones[milestoneIndex].toggleCompletion()
            goals[goalIndex].updateProgress()
            saveGoals()
        }
    }
    
    func setYearTheme(_ theme: String) {
        yearTheme = theme
        saveTheme()
    }
    
    // MARK: - Computed Properties
    
    var activeGoals: [Goal] {
        goals.filter { !$0.isCompleted }.sorted { $0.priority.rawValue > $1.priority.rawValue }
    }
    
    var completedGoals: [Goal] {
        goals.filter { $0.isCompleted }
    }
    
    var goalsByCategory: [GoalCategory: [Goal]] {
        Dictionary(grouping: goals, by: { $0.category })
    }
    
    var overallProgress: Double {
        guard !goals.isEmpty else { return 0 }
        let totalProgress = goals.reduce(0.0) { $0 + $1.progress }
        return totalProgress / Double(goals.count)
    }
    
    var upcomingDeadlines: [Goal] {
        let upcoming = goals.filter { goal in
            guard let days = goal.daysRemaining, !goal.isCompleted else { return false }
            return days >= 0 && days <= 30
        }
        return upcoming.sorted { ($0.daysRemaining ?? 0) < ($1.daysRemaining ?? 0) }
    }
}
