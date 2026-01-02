//
//  YearGridView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI

struct YearGridView: View {
    // Current date information
    private let currentDate = Date()
    private let calendar = Calendar.current
    
    // Grid configuration - 20 columns for 365 days
    private let columns = 20
    
    // Computed properties
    private var dayOfYear: Int {
        calendar.ordinality(of: .day, in: .year, for: currentDate) ?? 1
    }
    
    private var totalDaysInYear: Int {
        let year = calendar.component(.year, from: currentDate)
        let isLeapYear = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
        return isLeapYear ? 366 : 365
    }
    
    private var rows: Int {
        Int(ceil(Double(totalDaysInYear) / Double(columns)))
    }
    
    private var yearProgress: Double {
        Double(dayOfYear) / Double(totalDaysInYear)
    }
    
    private var currentYear: Int {
        calendar.component(.year, from: currentDate)
    }
    
    var body: some View {
        GeometryReader { geometry in
            let screenWidth = geometry.size.width
            let screenHeight = geometry.size.height
            
            // Layout constants
            let headerHeight: CGFloat = 90
            let statsHeight: CGFloat = 90
            let tabBarHeight: CGFloat = 90
            let spacing: CGFloat = 3
            
            // Calculate grid dimensions
            let gridPadding: CGFloat = 32
            let availableWidth = screenWidth - (gridPadding * 2)
            let availableHeight = screenHeight - headerHeight - statsHeight - tabBarHeight - 40
            
            let totalHSpacing = spacing * CGFloat(columns - 1)
            let totalVSpacing = spacing * CGFloat(rows - 1)
            
            let dotSizeFromWidth = (availableWidth - totalHSpacing) / CGFloat(columns)
            let dotSizeFromHeight = (availableHeight - totalVSpacing) / CGFloat(rows)
            let dotSize = min(dotSizeFromWidth, dotSizeFromHeight)
            
            // Actual grid size for centering
            let gridWidth = (dotSize * CGFloat(columns)) + totalHSpacing
            let gridHeight = (dotSize * CGFloat(rows)) + totalVSpacing
            
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 8) {
                        Text("YEAR TRACKER")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .tracking(6)
                            .foregroundColor(.white.opacity(0.9))
                        
                        Text("\(currentYear)")
                            .font(.system(size: 36, weight: .ultraLight, design: .default))
                            .foregroundColor(.white.opacity(0.25))
                    }
                    .frame(height: headerHeight)
                    .frame(maxWidth: .infinity)
                    
                    Spacer()
                    
                    // Centered grid
                    VStack(spacing: spacing) {
                        ForEach(0..<rows, id: \.self) { row in
                            HStack(spacing: spacing) {
                                ForEach(0..<columns, id: \.self) { col in
                                    let dayNumber = row * columns + col + 1
                                    let isPast = dayNumber < dayOfYear
                                    let isToday = dayNumber == dayOfYear
                                    let isValid = dayNumber <= totalDaysInYear
                                    
                                    if isValid {
                                        Circle()
                                            .fill(dotColor(isPast: isPast, isToday: isToday))
                                            .frame(width: dotSize, height: dotSize)
                                            .overlay(
                                                Circle()
                                                    .stroke(
                                                        isToday ? Color.white.opacity(0.7) : Color.clear,
                                                        lineWidth: 1.5
                                                    )
                                                    .scaleEffect(1.5)
                                            )
                                            .shadow(
                                                color: isToday ? Color.white.opacity(0.3) : Color.clear,
                                                radius: isToday ? 6 : 0
                                            )
                                    } else {
                                        Circle()
                                            .fill(Color.clear)
                                            .frame(width: dotSize, height: dotSize)
                                    }
                                }
                            }
                        }
                    }
                    .frame(width: gridWidth, height: gridHeight)
                    
                    Spacer()
                    
                    // Stats section - width matches grid
                    VStack(spacing: 16) {
                        // Progress bar - matches grid width
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 1)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 2)
                            
                            RoundedRectangle(cornerRadius: 1)
                                .fill(Color.white.opacity(0.9))
                                .frame(width: max(gridWidth * yearProgress, 2), height: 2)
                        }
                        .frame(width: gridWidth)
                        
                        // Stats row - matches grid width
                        HStack(spacing: 0) {
                            statItem(value: "\(dayOfYear)", label: "PASSED")
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 1, height: 32)
                            
                            statItem(value: String(format: "%.1f", yearProgress * 100) + "%", label: "COMPLETE")
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 1, height: 32)
                            
                            statItem(value: "\(totalDaysInYear - dayOfYear)", label: "LEFT")
                        }
                        .frame(width: gridWidth)
                    }
                    .frame(height: statsHeight)
                    .padding(.bottom, tabBarHeight)
                }
            }
        }
    }
    
    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .light, design: .monospaced))
                .foregroundColor(.white.opacity(0.95))
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .tracking(1.5)
                .foregroundColor(.white.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
    }
    
    private func dotColor(isPast: Bool, isToday: Bool) -> Color {
        if isToday {
            return .white
        } else if isPast {
            return .white.opacity(0.85)
        } else {
            return .white.opacity(0.12)
        }
    }
}

#Preview {
    YearGridView()
}
