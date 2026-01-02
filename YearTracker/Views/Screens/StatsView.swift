//
//  StatsView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 01/01/26.
//

import SwiftUI

struct StatsView: View {
    private let currentDate = Date()
    private let calendar = Calendar.current
    
    private var dayOfYear: Int {
        calendar.ordinality(of: .day, in: .year, for: currentDate) ?? 1
    }
    
    private var totalDaysInYear: Int {
        let year = calendar.component(.year, from: currentDate)
        let isLeapYear = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
        return isLeapYear ? 366 : 365
    }
    
    private var yearProgress: Double {
        Double(dayOfYear) / Double(totalDaysInYear)
    }
    
    private var currentMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        return formatter.string(from: currentDate).uppercased()
    }
    
    private var currentWeekOfYear: Int {
        calendar.component(.weekOfYear, from: currentDate)
    }
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 8) {
                        Text("STATISTICS")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .tracking(6)
                            .foregroundColor(.white.opacity(0.9))
                        
                        Text("Your Year in Numbers")
                            .font(.system(size: 16, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.top, 24)
                    
                    // Year Progress Ring
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 8)
                            .frame(width: 180, height: 180)
                        
                        Circle()
                            .trim(from: 0, to: yearProgress)
                            .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 180, height: 180)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 4) {
                            Text(String(format: "%.1f", yearProgress * 100) + "%")
                                .font(.system(size: 36, weight: .light, design: .monospaced))
                                .foregroundColor(.white)
                            Text("COMPLETE")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .tracking(2)
                                .foregroundColor(.white.opacity(0.4))
                        }
                    }
                    .padding(.vertical, 20)
                    
                    // Stats Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(value: "\(dayOfYear)", label: "DAYS PASSED", icon: "checkmark.circle")
                        StatCard(value: "\(totalDaysInYear - dayOfYear)", label: "DAYS LEFT", icon: "circle.dashed")
                        StatCard(value: "\(currentWeekOfYear)", label: "CURRENT WEEK", icon: "calendar")
                        StatCard(value: currentMonth, label: "CURRENT MONTH", icon: "calendar.badge.clock", isSmallText: true)
                    }
                    .padding(.horizontal, 24)
                    
                    Spacer()
                        .frame(height: 100)
                }
            }
        }
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    var isSmallText: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.white.opacity(0.4))
            
            Text(value)
                .font(.system(size: isSmallText ? 18 : 28, weight: .light, design: .monospaced))
                .foregroundColor(.white.opacity(0.95))
            
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .tracking(1)
                .foregroundColor(.white.opacity(0.35))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
    }
}

#Preview {
    StatsView()
}
