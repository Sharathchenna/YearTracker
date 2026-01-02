//
//  Goal.swift
//  YearTracker
//
//  Created by Sharath Chenna on 02/01/26.
//

import Foundation
import SwiftUI

/// Goal category with associated color and icon
enum GoalCategory: String, Codable, CaseIterable {
    case personal = "Personal"
    case health = "Health"
    case career = "Career"
    case financial = "Financial"
    case learning = "Learning"
    case relationships = "Relationships"
    case creative = "Creative"
    
    var icon: String {
        switch self {
        case .personal: return "person.fill"
        case .health: return "heart.fill"
        case .career: return "briefcase.fill"
        case .financial: return "dollarsign.circle.fill"
        case .learning: return "book.fill"
        case .relationships: return "person.2.fill"
        case .creative: return "paintbrush.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .personal: return Color(hue: 0.75, saturation: 0.5, brightness: 0.8) // Purple
        case .health: return Color(hue: 0.0, saturation: 0.6, brightness: 0.9)   // Red
        case .career: return Color(hue: 0.6, saturation: 0.5, brightness: 0.8)   // Blue
        case .financial: return Color(hue: 0.15, saturation: 0.7, brightness: 0.9) // Gold
        case .learning: return Color(hue: 0.55, saturation: 0.5, brightness: 0.8) // Teal
        case .relationships: return Color(hue: 0.9, saturation: 0.5, brightness: 0.85) // Pink
        case .creative: return Color(hue: 0.08, saturation: 0.6, brightness: 0.9) // Orange
        }
    }
}

/// Priority level for goals
enum GoalPriority: Int, Codable, CaseIterable {
    case low = 1
    case medium = 2
    case high = 3
    
    var label: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "chevron.down"
        case .medium: return "minus"
        case .high: return "chevron.up"
        }
    }
}

/// Main Goal model
struct Goal: Identifiable, Codable {
    var id = UUID()
    var title: String
    var description: String
    var category: GoalCategory
    var priority: GoalPriority
    var targetDate: Date?
    var createdDate: Date
    var completedDate: Date?
    var progress: Double // 0.0 to 1.0
    var milestones: [Milestone]
    var isCompleted: Bool
    var yearTheme: String? // Optional theme for the year
    
    init(
        title: String,
        description: String = "",
        category: GoalCategory = .personal,
        priority: GoalPriority = .medium,
        targetDate: Date? = nil,
        milestones: [Milestone] = []
    ) {
        self.title = title
        self.description = description
        self.category = category
        self.priority = priority
        self.targetDate = targetDate
        self.createdDate = Date()
        self.completedDate = nil
        self.progress = 0.0
        self.milestones = milestones
        self.isCompleted = false
        self.yearTheme = nil
    }
    
    /// Calculate progress based on completed milestones
    mutating func updateProgress() {
        guard !milestones.isEmpty else {
            return
        }
        let completedCount = milestones.filter { $0.isCompleted }.count
        progress = Double(completedCount) / Double(milestones.count)
        isCompleted = progress >= 1.0
        if isCompleted && completedDate == nil {
            completedDate = Date()
        }
    }
    
    /// Days remaining until target date
    var daysRemaining: Int? {
        guard let target = targetDate else { return nil }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: target)
        return components.day
    }
}

/// Milestone within a goal
struct Milestone: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool
    var completedDate: Date?
    
    init(title: String, isCompleted: Bool = false) {
        self.title = title
        self.isCompleted = isCompleted
        self.completedDate = nil
    }
    
    mutating func toggleCompletion() {
        isCompleted.toggle()
        completedDate = isCompleted ? Date() : nil
    }
}
