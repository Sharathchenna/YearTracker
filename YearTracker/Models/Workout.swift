//
//  Workout.swift
//  YearTracker
//
//  Created by Sharath Chenna on 04/01/26.
//

import Foundation
import SwiftUI

/// Represents a single workout session
struct Workout: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var duration: TimeInterval // in seconds
    var notes: String
    var type: WorkoutType
    
    init(date: Date = Date(), duration: TimeInterval = 0, notes: String = "", type: WorkoutType = .gym) {
        self.id = UUID()
        self.date = date
        self.duration = duration
        self.notes = notes
        self.type = type
    }
    
    /// Formatted duration string
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

/// Type of workout
enum WorkoutType: String, Codable, CaseIterable {
    case gym = "Gym"
    case cardio = "Cardio"
    case yoga = "Yoga"
    case sports = "Sports"
    case home = "Home"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .gym: return "dumbbell.fill"
        case .cardio: return "figure.run"
        case .yoga: return "figure.yoga"
        case .sports: return "sportscourt.fill"
        case .home: return "house.fill"
        case .other: return "star.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .gym: return Color(hue: 0.6, saturation: 0.5, brightness: 0.9)      // Blue
        case .cardio: return Color(hue: 0.0, saturation: 0.6, brightness: 0.9)   // Red
        case .yoga: return Color(hue: 0.8, saturation: 0.4, brightness: 0.85)    // Purple
        case .sports: return Color(hue: 0.35, saturation: 0.6, brightness: 0.8)  // Green
        case .home: return Color(hue: 0.1, saturation: 0.6, brightness: 0.9)     // Orange
        case .other: return Color(hue: 0.15, saturation: 0.7, brightness: 0.9)   // Gold
        }
    }
}
