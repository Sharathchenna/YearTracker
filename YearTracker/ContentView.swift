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
    
    // Grid configuration - calculate optimal columns/rows for 365 days
    private let columns = 20  // 20 columns × 19 rows = 380 slots (fits 365-366 days)
    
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
            let horizontalPadding: CGFloat = 20
            
            // Calculate available space
            let headerHeight: CGFloat = 100
            let statsHeight: CGFloat = 120
            let availableWidth = screenWidth - (horizontalPadding * 2)
            let availableHeight = screenHeight - headerHeight - statsHeight - 40
            
            // Calculate dot size to fill space
            let spacing: CGFloat = 2
            let totalHSpacing = spacing * CGFloat(columns - 1)
            let totalVSpacing = spacing * CGFloat(rows - 1)
            
            let dotSizeFromWidth = (availableWidth - totalHSpacing) / CGFloat(columns)
            let dotSizeFromHeight = (availableHeight - totalVSpacing) / CGFloat(rows)
            let dotSize = min(dotSizeFromWidth, dotSizeFromHeight)
            
            ZStack {
                // Background
                Color(hex: "0A0A0A")
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 6) {
                        Text("DAY OF THE YEAR")
                            .font(.system(size: 9, weight: .medium, design: .monospaced))
                            .tracking(2)
                            .foregroundColor(Color(hex: "505050"))
                        
                        Text("YEAR TRACKER")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .tracking(4)
                            .foregroundColor(Color(hex: "FFFFFF"))
                        
                        Text("\(currentYear)")
                            .font(.system(size: 28, weight: .ultraLight, design: .default))
                            .foregroundColor(Color(hex: "404040"))
                    }
                    .frame(height: headerHeight)
                    
                    // The 365-day grid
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
                                                        isToday ? Color(hex: "FF6B6B") : Color.clear,
                                                        lineWidth: 1.5
                                                    )
                                            )
                                            .shadow(
                                                color: isToday ? Color(hex: "FF6B6B").opacity(0.6) : Color.clear,
                                                radius: isToday ? 5 : 0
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
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, horizontalPadding)
                    
                    Spacer()
                    
                    // Progress stats
                    VStack(spacing: 16) {
                        // Progress bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color(hex: "1A1A1A"))
                                    .frame(height: 5)
                                
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "FF6B6B"), Color(hex: "FF8E53")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: max(geo.size.width * yearProgress, 5), height: 5)
                            }
                        }
                        .frame(height: 5)
                        .padding(.horizontal, 24)
                        
                        // Stats
                        HStack(spacing: 0) {
                            statItem(value: "\(dayOfYear)", label: "DAYS PASSED")
                            statItem(value: String(format: "%.1f%%", yearProgress * 100), label: "COMPLETE")
                            statItem(value: "\(totalDaysInYear - dayOfYear)", label: "DAYS LEFT")
                        }
                        .padding(.horizontal, 16)
                    }
                    .frame(height: statsHeight)
                    .padding(.bottom, 20)
                }
            }
        }
    }
    
    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .light, design: .monospaced))
                .foregroundColor(Color(hex: "FFFFFF"))
            Text(label)
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .tracking(1)
                .foregroundColor(Color(hex: "404040"))
        }
        .frame(maxWidth: .infinity)
    }
    
    private func dotColor(isPast: Bool, isToday: Bool) -> Color {
        if isToday {
            return Color(hex: "FF6B6B")
        } else if isPast {
            return Color(hex: "E8E8E8")
        } else {
            return Color(hex: "2A2A2A")
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    ContentView()
}
