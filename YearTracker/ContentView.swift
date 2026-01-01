//
//  ContentView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI

struct ContentView: View {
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
            let horizontalPadding: CGFloat = 24
            
            // Calculate available space
            let headerHeight: CGFloat = 120
            let statsHeight: CGFloat = 140
            let verticalPadding: CGFloat = 60
            let availableWidth = screenWidth - (horizontalPadding * 2)
            let availableHeight = screenHeight - headerHeight - statsHeight - verticalPadding
            
            // Calculate dot size to fill space with generous spacing
            let spacing: CGFloat = 3
            let totalHSpacing = spacing * CGFloat(columns - 1)
            let totalVSpacing = spacing * CGFloat(rows - 1)
            
            let dotSizeFromWidth = (availableWidth - totalHSpacing) / CGFloat(columns)
            let dotSizeFromHeight = (availableHeight - totalVSpacing) / CGFloat(rows)
            let dotSize = min(dotSizeFromWidth, dotSizeFromHeight)
            
            ZStack {
                // Pure black background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: 24)
                    
                    // Header - Minimalist
                    VStack(spacing: 12) {
                        Text("YEAR TRACKER")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .tracking(6)
                            .foregroundColor(.white.opacity(0.9))
                        
                        Text("\(currentYear)")
                            .font(.system(size: 42, weight: .ultraLight, design: .default))
                            .foregroundColor(.white.opacity(0.25))
                    }
                    .frame(height: headerHeight - 24)
                    
                    Spacer()
                    
                    // The 365-day grid - centered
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
                                                        isToday ? Color.white.opacity(0.8) : Color.clear,
                                                        lineWidth: 1.5
                                                    )
                                                    .scaleEffect(1.4)
                                            )
                                            .shadow(
                                                color: isToday ? Color.white.opacity(0.4) : Color.clear,
                                                radius: isToday ? 8 : 0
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
                    .padding(.horizontal, horizontalPadding)
                    
                    Spacer()
                    
                    // Progress section - clean and minimal
                    VStack(spacing: 24) {
                        // Progress bar - thin and elegant
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                // Track
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(Color.white.opacity(0.1))
                                    .frame(height: 2)
                                
                                // Fill
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(Color.white.opacity(0.9))
                                    .frame(width: max(geo.size.width * yearProgress, 2), height: 2)
                            }
                        }
                        .frame(height: 2)
                        .padding(.horizontal, 32)
                        
                        // Stats - minimal typography
                        HStack(spacing: 0) {
                            statItem(value: "\(dayOfYear)", label: "PASSED")
                            
                            // Subtle divider
                            Rectangle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 1, height: 40)
                            
                            statItem(value: String(format: "%.1f", yearProgress * 100) + "%", label: "COMPLETE")
                            
                            // Subtle divider
                            Rectangle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 1, height: 40)
                            
                            statItem(value: "\(totalDaysInYear - dayOfYear)", label: "LEFT")
                        }
                        .padding(.horizontal, 24)
                    }
                    .frame(height: statsHeight)
                    .padding(.bottom, 32)
                }
            }
        }
    }
    
    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 26, weight: .light, design: .monospaced))
                .foregroundColor(.white.opacity(0.95))
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .tracking(2)
                .foregroundColor(.white.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
    }
    
    private func dotColor(isPast: Bool, isToday: Bool) -> Color {
        if isToday {
            return .white
        } else if isPast {
            return .white.opacity(0.9)
        } else {
            return .white.opacity(0.12)
        }
    }
}

#Preview {
    ContentView()
}
