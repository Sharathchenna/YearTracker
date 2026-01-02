//
//  GoalsView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI

struct GoalsView: View {
    @StateObject private var store = GoalStore()
    @State private var showingAddGoal = false
    @State private var selectedGoal: Goal? = nil
    @State private var showingThemeEditor = false
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Header
                    headerSection
                    
                    // Year Theme (if set)
                    if !store.yearTheme.isEmpty {
                        yearThemeCard
                    } else {
                        setThemePrompt
                    }
                    
                    // Overall Progress
                    if !store.goals.isEmpty {
                        overallProgressSection
                    }
                    
                    // Active Goals
                    if !store.activeGoals.isEmpty {
                        activeGoalsSection
                    }
                    
                    // Completed Goals
                    if !store.completedGoals.isEmpty {
                        completedGoalsSection
                    }
                    
                    // Empty State
                    if store.goals.isEmpty {
                        emptyStateView
                    }
                    
                    Spacer()
                        .frame(height: 120)
                }
                .padding(.horizontal, 20)
            }
        }
        .sheet(isPresented: $showingAddGoal) {
            AddGoalView(store: store)
        }
        .sheet(item: $selectedGoal) { goal in
            GoalDetailView(goal: goal, store: store)
        }
        .sheet(isPresented: $showingThemeEditor) {
            YearThemeEditorView(store: store)
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("GOALS")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(6)
                .foregroundColor(.white.opacity(0.9))
            
            Text("Your Vision for 2026")
                .font(.system(size: 16, weight: .light, design: .default))
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(.top, 24)
    }
    
    // MARK: - Year Theme Card
    private var yearThemeCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("YEAR THEME")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Button(action: { showingThemeEditor = true }) {
                    Image(systemName: "pencil")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            
            Text("\"\(store.yearTheme)\"")
                .font(.system(size: 24, weight: .light, design: .serif))
                .italic()
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .padding(.vertical, 8)
        }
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
    
    // MARK: - Set Theme Prompt
    private var setThemePrompt: some View {
        Button(action: { showingThemeEditor = true }) {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 18))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Set Your Year Theme")
                        .font(.system(size: 14, weight: .medium))
                    Text("One word to guide your 2026")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.3))
            }
            .foregroundColor(.white.opacity(0.9))
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Overall Progress
    private var overallProgressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("OVERALL PROGRESS")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Text("\(Int(store.overallProgress * 100))%")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.9))
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.7), .white.opacity(0.9)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(geo.size.width * store.overallProgress, 4))
                }
            }
            .frame(height: 6)
            
            // Stats row
            HStack(spacing: 0) {
                StatPill(value: "\(store.activeGoals.count)", label: "Active")
                StatPill(value: "\(store.completedGoals.count)", label: "Done")
                StatPill(value: "\(store.goals.count)", label: "Total")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Active Goals Section
    private var activeGoalsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("ACTIVE GOALS")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Button(action: { showingAddGoal = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            ForEach(store.activeGoals) { goal in
                GoalCard(goal: goal) {
                    selectedGoal = goal
                }
            }
        }
    }
    
    // MARK: - Completed Goals Section
    private var completedGoalsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("COMPLETED")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.5))
            
            ForEach(store.completedGoals) { goal in
                CompletedGoalRow(goal: goal)
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()
                .frame(height: 40)
            
            Image(systemName: "target")
                .font(.system(size: 56, weight: .ultraLight))
                .foregroundColor(.white.opacity(0.2))
            
            VStack(spacing: 8) {
                Text("No goals yet")
                    .font(.system(size: 20, weight: .light))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("Set meaningful goals to track\nyour journey through 2026")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.35))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            
            Button(action: { showingAddGoal = true }) {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                    Text("ADD YOUR FIRST GOAL")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .tracking(1)
                }
                .foregroundColor(.black)
                .padding(.horizontal, 28)
                .padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.95))
                )
            }
            .padding(.top, 8)
        }
    }
}

// MARK: - Supporting Views

struct StatPill: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.9))
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}

struct GoalCard: View {
    let goal: Goal
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                // Header row
                HStack(spacing: 12) {
                    // Category icon
                    ZStack {
                        Circle()
                            .fill(goal.category.color.opacity(0.2))
                            .frame(width: 36, height: 36)
                        Image(systemName: goal.category.icon)
                            .font(.system(size: 14))
                            .foregroundColor(goal.category.color)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.95))
                            .lineLimit(1)
                        
                        Text(goal.category.rawValue)
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    // Priority indicator
                    Image(systemName: goal.priority.icon)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(priorityColor(goal.priority))
                }
                
                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.1))
                        
                        RoundedRectangle(cornerRadius: 3)
                            .fill(goal.category.color.opacity(0.8))
                            .frame(width: max(geo.size.width * goal.progress, 0))
                    }
                }
                .frame(height: 4)
                
                // Bottom row
                HStack {
                    // Milestones count
                    if !goal.milestones.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 10))
                            Text("\(goal.milestones.filter { $0.isCompleted }.count)/\(goal.milestones.count)")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                        }
                        .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    // Days remaining
                    if let days = goal.daysRemaining {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                            Text(days == 0 ? "Today" : "\(days)d left")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                        }
                        .foregroundColor(days <= 7 ? .orange.opacity(0.8) : .white.opacity(0.4))
                    }
                    
                    // Progress percentage
                    Text("\(Int(goal.progress * 100))%")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(goal.category.color.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    private func priorityColor(_ priority: GoalPriority) -> Color {
        switch priority {
        case .low: return .green.opacity(0.6)
        case .medium: return .yellow.opacity(0.6)
        case .high: return .red.opacity(0.6)
        }
    }
}

struct CompletedGoalRow: View {
    let goal: Goal
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(.green.opacity(0.6))
            
            Text(goal.title)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.5))
                .strikethrough(color: .white.opacity(0.3))
            
            Spacer()
            
            if let date = goal.completedDate {
                Text(date, style: .date)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.white.opacity(0.3))
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    GoalsView()
}
