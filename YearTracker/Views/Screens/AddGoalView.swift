//
//  AddGoalView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 02/01/26.
//

import SwiftUI

struct AddGoalView: View {
    @ObservedObject var store: GoalStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var description = ""
    @State private var category: GoalCategory = .personal
    @State private var priority: GoalPriority = .medium
    @State private var hasDeadline = false
    @State private var targetDate = Date()
    @State private var milestones: [String] = [""]
    
    @FocusState private var focusedField: Field?
    
    enum Field: Hashable {
        case title, description, milestone(Int)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Title Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("GOAL TITLE")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .tracking(2)
                                .foregroundColor(.white.opacity(0.5))
                            
                            TextField("What do you want to achieve?", text: $title)
                                .font(.system(size: 18, weight: .light))
                                .foregroundColor(.white)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.05))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                        )
                                )
                                .focused($focusedField, equals: .title)
                        }
                        
                        // Description Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("DESCRIPTION (OPTIONAL)")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .tracking(2)
                                .foregroundColor(.white.opacity(0.5))
                            
                            TextField("Why is this important to you?", text: $description, axis: .vertical)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(.white.opacity(0.8))
                                .lineLimit(3...5)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.05))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                        )
                                )
                                .focused($focusedField, equals: .description)
                        }
                        
                        // Category Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("CATEGORY")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .tracking(2)
                                .foregroundColor(.white.opacity(0.5))
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 10) {
                                ForEach(GoalCategory.allCases, id: \.self) { cat in
                                    CategoryButton(
                                        category: cat,
                                        isSelected: category == cat
                                    ) {
                                        withAnimation(.easeInOut(duration: 0.15)) {
                                            category = cat
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Priority Selection
                        VStack(alignment: .leading, spacing: 12) {
                            Text("PRIORITY")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .tracking(2)
                                .foregroundColor(.white.opacity(0.5))
                            
                            HStack(spacing: 12) {
                                ForEach(GoalPriority.allCases, id: \.self) { p in
                                    PriorityButton(
                                        priority: p,
                                        isSelected: priority == p
                                    ) {
                                        withAnimation(.easeInOut(duration: 0.15)) {
                                            priority = p
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Deadline Toggle
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(isOn: $hasDeadline.animation()) {
                                HStack(spacing: 10) {
                                    Image(systemName: "calendar")
                                        .foregroundColor(.white.opacity(0.5))
                                    Text("Set a deadline")
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(.white.opacity(0.9))
                                }
                            }
                            .tint(.white)
                            
                            if hasDeadline {
                                DatePicker(
                                    "Target Date",
                                    selection: $targetDate,
                                    in: Date()...,
                                    displayedComponents: .date
                                )
                                .datePickerStyle(.graphical)
                                .colorScheme(.dark)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white.opacity(0.03))
                                )
                            }
                        }
                        
                        // Milestones
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("MILESTONES")
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .tracking(2)
                                    .foregroundColor(.white.opacity(0.5))
                                
                                Spacer()
                                
                                Text("Break your goal into steps")
                                    .font(.system(size: 10, weight: .regular))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                            
                            VStack(spacing: 8) {
                                ForEach(milestones.indices, id: \.self) { index in
                                    HStack(spacing: 12) {
                                        Circle()
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                                            .frame(width: 18, height: 18)
                                        
                                        TextField("Milestone \(index + 1)", text: $milestones[index])
                                            .font(.system(size: 14, weight: .regular))
                                            .foregroundColor(.white.opacity(0.9))
                                            .focused($focusedField, equals: .milestone(index))
                                        
                                        if milestones.count > 1 {
                                            Button(action: {
                                                milestones.remove(at: index)
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .font(.system(size: 16))
                                                    .foregroundColor(.white.opacity(0.3))
                                            }
                                        }
                                    }
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.white.opacity(0.03))
                                    )
                                }
                                
                                // Add milestone button
                                Button(action: {
                                    milestones.append("")
                                    focusedField = .milestone(milestones.count - 1)
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "plus.circle")
                                            .font(.system(size: 14))
                                        Text("Add milestone")
                                            .font(.system(size: 12, weight: .medium))
                                    }
                                    .foregroundColor(.white.opacity(0.5))
                                    .padding(.vertical, 12)
                                }
                            }
                        }
                        
                        Spacer()
                            .frame(height: 80)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.6))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveGoal()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(title.isEmpty ? .white.opacity(0.3) : .white)
                    .disabled(title.isEmpty)
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
        }
    }
    
    private func saveGoal() {
        let validMilestones = milestones
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .map { Milestone(title: $0) }
        
        let goal = Goal(
            title: title,
            description: description,
            category: category,
            priority: priority,
            targetDate: hasDeadline ? targetDate : nil,
            milestones: validMilestones
        )
        
        store.addGoal(goal)
        dismiss()
    }
}

// MARK: - Category Button
struct CategoryButton: View {
    let category: GoalCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? category.color.opacity(0.3) : Color.white.opacity(0.05))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: category.icon)
                        .font(.system(size: 18))
                        .foregroundColor(isSelected ? category.color : .white.opacity(0.5))
                }
                
                Text(category.rawValue)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isSelected ? .white.opacity(0.9) : .white.opacity(0.4))
            }
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? category.color.opacity(0.1) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? category.color.opacity(0.4) : Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Priority Button
struct PriorityButton: View {
    let priority: GoalPriority
    let isSelected: Bool
    let action: () -> Void
    
    private var color: Color {
        switch priority {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .red
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: priority.icon)
                    .font(.system(size: 10, weight: .bold))
                Text(priority.label)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(isSelected ? color : .white.opacity(0.4))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? color.opacity(0.15) : Color.white.opacity(0.03))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isSelected ? color.opacity(0.5) : Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AddGoalView(store: GoalStore())
}
