//
//  GoalDetailView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 02/01/26.
//

import SwiftUI

struct GoalDetailView: View {
    let goal: Goal
    @ObservedObject var store: GoalStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingDeleteConfirm = false
    @State private var localGoal: Goal
    
    init(goal: Goal, store: GoalStore) {
        self.goal = goal
        self.store = store
        self._localGoal = State(initialValue: goal)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header Card
                        headerCard
                        
                        // Progress Section
                        progressSection
                        
                        // Milestones Section
                        if !localGoal.milestones.isEmpty {
                            milestonesSection
                        }
                        
                        // Description
                        if !localGoal.description.isEmpty {
                            descriptionSection
                        }
                        
                        // Details
                        detailsSection
                        
                        // Delete Button
                        deleteButton
                        
                        Spacer()
                            .frame(height: 40)
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .alert("Delete Goal?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    store.deleteGoal(goal)
                    dismiss()
                }
            } message: {
                Text("This action cannot be undone.")
            }
        }
    }
    
    // MARK: - Header Card
    private var headerCard: some View {
        VStack(spacing: 16) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(localGoal.category.color.opacity(0.2))
                    .frame(width: 64, height: 64)
                
                Image(systemName: localGoal.category.icon)
                    .font(.system(size: 26))
                    .foregroundColor(localGoal.category.color)
            }
            
            // Title
            Text(localGoal.title)
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.white.opacity(0.95))
                .multilineTextAlignment(.center)
            
            // Category & Priority
            HStack(spacing: 16) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(localGoal.category.color)
                        .frame(width: 8, height: 8)
                    Text(localGoal.category.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                HStack(spacing: 6) {
                    Image(systemName: localGoal.priority.icon)
                        .font(.system(size: 10, weight: .bold))
                    Text(localGoal.priority.label)
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(priorityColor)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(localGoal.category.color.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Progress Section
    private var progressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("PROGRESS")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Text("\(Int(localGoal.progress * 100))%")
                    .font(.system(size: 18, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.9))
            }
            
            // Large progress ring
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.1), lineWidth: 12)
                
                Circle()
                    .trim(from: 0, to: localGoal.progress)
                    .stroke(localGoal.category.color, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: localGoal.progress)
                
                VStack(spacing: 4) {
                    if localGoal.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 36, weight: .light))
                            .foregroundColor(.green)
                    } else {
                        Text("\(Int(localGoal.progress * 100))")
                            .font(.system(size: 36, weight: .light, design: .rounded))
                            .foregroundColor(.white)
                        Text("percent")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(.white.opacity(0.4))
                    }
                }
            }
            .frame(width: 140, height: 140)
            .padding(.vertical, 8)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Milestones Section
    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("MILESTONES")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
                
                Text("\(localGoal.milestones.filter { $0.isCompleted }.count)/\(localGoal.milestones.count)")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.4))
            }
            
            VStack(spacing: 0) {
                ForEach(localGoal.milestones.indices, id: \.self) { index in
                    MilestoneRow(
                        milestone: localGoal.milestones[index],
                        color: localGoal.category.color,
                        isLast: index == localGoal.milestones.count - 1
                    ) {
                        toggleMilestone(at: index)
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Description Section
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("WHY THIS MATTERS")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.5))
            
            Text(localGoal.description)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
                .lineSpacing(4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Details Section
    private var detailsSection: some View {
        VStack(spacing: 0) {
            if let days = localGoal.daysRemaining {
                DetailRow(icon: "clock", label: "Deadline", value: days == 0 ? "Today!" : "\(days) days left")
            }
            
            DetailRow(icon: "calendar", label: "Created", value: localGoal.createdDate.formatted(date: .abbreviated, time: .omitted))
            
            if let completed = localGoal.completedDate {
                DetailRow(icon: "checkmark.circle", label: "Completed", value: completed.formatted(date: .abbreviated, time: .omitted))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.03))
        )
    }
    
    // MARK: - Delete Button
    private var deleteButton: some View {
        Button(action: { showingDeleteConfirm = true }) {
            HStack(spacing: 8) {
                Image(systemName: "trash")
                    .font(.system(size: 14))
                Text("Delete Goal")
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(.red.opacity(0.7))
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.red.opacity(0.1))
            )
        }
    }
    
    // MARK: - Helpers
    private var priorityColor: Color {
        switch localGoal.priority {
        case .low: return .green.opacity(0.7)
        case .medium: return .yellow.opacity(0.7)
        case .high: return .red.opacity(0.7)
        }
    }
    
    private func toggleMilestone(at index: Int) {
        localGoal.milestones[index].toggleCompletion()
        localGoal.updateProgress()
        store.updateGoal(localGoal)
    }
}

// MARK: - Milestone Row
struct MilestoneRow: View {
    let milestone: Milestone
    let color: Color
    let isLast: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 16) {
                // Checkbox
                ZStack {
                    Circle()
                        .stroke(milestone.isCompleted ? color : Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if milestone.isCompleted {
                        Circle()
                            .fill(color)
                            .frame(width: 16, height: 16)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                // Title
                Text(milestone.title)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(milestone.isCompleted ? .white.opacity(0.4) : .white.opacity(0.9))
                    .strikethrough(milestone.isCompleted, color: .white.opacity(0.3))
                
                Spacer()
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 4)
        }
        .buttonStyle(.plain)
        
        if !isLast {
            Divider()
                .background(Color.white.opacity(0.08))
        }
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 24)
            
            Text(label)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.6))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(16)
    }
}

#Preview {
    GoalDetailView(
        goal: Goal(
            title: "Learn SwiftUI",
            description: "Master SwiftUI to build beautiful iOS apps",
            category: .learning,
            priority: .high,
            targetDate: Calendar.current.date(byAdding: .month, value: 3, to: Date()),
            milestones: [
                Milestone(title: "Complete basics tutorial"),
                Milestone(title: "Build first app"),
                Milestone(title: "Learn animations"),
                Milestone(title: "Master state management")
            ]
        ),
        store: GoalStore()
    )
}
