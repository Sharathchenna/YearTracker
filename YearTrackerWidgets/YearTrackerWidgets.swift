//
//  YearTrackerWidgets.swift
//  YearTrackerWidgets
//
//  Created by Sharath Chenna on 01/01/26.
//

import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct YearTrackerEntry: TimelineEntry {
    let date: Date
    let dayOfYear: Int
    let totalDaysInYear: Int
    let dayOfWeek: Int
    let weekOfYear: Int
    let totalWeeksInYear: Int
    let yearProgress: Double
    let monthProgress: Double
    let quarterProgress: Double
    let currentMonth: String
    let currentMonthNumber: Int
    let currentQuarter: Int
    let daysInCurrentMonth: Int
    let dayOfMonth: Int
    let weekdaysLeft: Int
    let weekendsLeft: Int
    let hoursLeftInYear: Int
    let currentYear: Int
    let gymContributionDays: [GymContributionDay]
    let gymWorkoutsLast28Days: Int
    let gymCurrentStreak: Int
    let gymLongestStreak: Int
}

struct GymContributionDay: Identifiable {
    let id = UUID()
    let date: Date
    let workoutCount: Int
    let didWorkout: Bool
}

struct GymWorkout: Identifiable, Codable {
    var id: UUID
    var date: Date
    var duration: TimeInterval
    var notes: String
    var type: String
}

// MARK: - Timeline Provider
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> YearTrackerEntry {
        createEntry(for: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (YearTrackerEntry) -> ()) {
        let entry = createEntry(for: Date())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<YearTrackerEntry>) -> ()) {
        let currentDate = Date()
        let entry = createEntry(for: currentDate)
        
        // Update at midnight
        let calendar = Calendar.current
        let tomorrow = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: currentDate)!)
        
        let timeline = Timeline(entries: [entry], policy: .after(tomorrow))
        completion(timeline)
    }
    
    private func createEntry(for date: Date) -> YearTrackerEntry {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let isLeapYear = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
        let totalDays = isLeapYear ? 366 : 365
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let dayOfWeek = calendar.component(.weekday, from: date)
        let weekOfYear = calendar.component(.weekOfYear, from: date)
        let monthNumber = calendar.component(.month, from: date)
        let dayOfMonth = calendar.component(.day, from: date)
        
        // Month name
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        let monthName = formatter.string(from: date).uppercased()
        
        // Days in current month
        let daysInMonth = calendar.range(of: .day, in: .month, for: date)?.count ?? 30
        
        // Month progress
        let monthProgress = Double(dayOfMonth) / Double(daysInMonth)
        
        // Quarter calculation
        let quarter = ((monthNumber - 1) / 3) + 1
        let quarterStartMonth = (quarter - 1) * 3 + 1
        var quarterStartComponents = DateComponents()
        quarterStartComponents.year = year
        quarterStartComponents.month = quarterStartMonth
        quarterStartComponents.day = 1
        let quarterStart = calendar.date(from: quarterStartComponents)!
        
        var quarterEndComponents = DateComponents()
        quarterEndComponents.year = year
        quarterEndComponents.month = quarterStartMonth + 3
        quarterEndComponents.day = 1
        let quarterEnd = calendar.date(from: quarterEndComponents)!
        
        let daysInQuarter = calendar.dateComponents([.day], from: quarterStart, to: quarterEnd).day ?? 91
        let daysIntoQuarter = calendar.dateComponents([.day], from: quarterStart, to: date).day ?? 0
        let quarterProgress = Double(daysIntoQuarter) / Double(daysInQuarter)
        
        // Total weeks in year
        let totalWeeks = calendar.range(of: .weekOfYear, in: .year, for: date)?.count ?? 52
        
        // Calculate weekdays and weekends left
        var weekdaysLeft = 0
        var weekendsLeft = 0
        var currentDay = date
        let endOfYear = calendar.date(from: DateComponents(year: year, month: 12, day: 31))!
        
        while currentDay <= endOfYear {
            let weekday = calendar.component(.weekday, from: currentDay)
            if weekday == 1 || weekday == 7 {
                weekendsLeft += 1
            } else {
                weekdaysLeft += 1
            }
            currentDay = calendar.date(byAdding: .day, value: 1, to: currentDay)!
        }
        
        // Hours left in year
        let hoursLeft = (totalDays - dayOfYear) * 24

        // Gym contributions (last 28 days)
        let workouts = loadWorkouts()
        let gymContributionDays = buildGymContributionDays(using: workouts, referenceDate: date)
        let gymWorkoutsLast28Days = gymContributionDays.reduce(0) { $0 + $1.workoutCount }
        let gymCurrentStreak = calculateCurrentStreak(using: workouts, referenceDate: date)
        let gymLongestStreak = calculateLongestStreak(in: workouts, referenceDate: date)
        
        return YearTrackerEntry(
            date: date,
            dayOfYear: dayOfYear,
            totalDaysInYear: totalDays,
            dayOfWeek: dayOfWeek,
            weekOfYear: weekOfYear,
            totalWeeksInYear: totalWeeks,
            yearProgress: Double(dayOfYear) / Double(totalDays),
            monthProgress: monthProgress,
            quarterProgress: quarterProgress,
            currentMonth: monthName,
            currentMonthNumber: monthNumber,
            currentQuarter: quarter,
            daysInCurrentMonth: daysInMonth,
            dayOfMonth: dayOfMonth,
            weekdaysLeft: weekdaysLeft,
            weekendsLeft: weekendsLeft / 2, // Convert to weekend count
            hoursLeftInYear: hoursLeft,
            currentYear: year,
            gymContributionDays: gymContributionDays,
            gymWorkoutsLast28Days: gymWorkoutsLast28Days,
            gymCurrentStreak: gymCurrentStreak,
            gymLongestStreak: gymLongestStreak
        )
    }

    private func loadWorkouts() -> [GymWorkout] {
        let key = "yeartracker_workouts"
        guard let data = SharedDefaults.suite.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([GymWorkout].self, from: data)) ?? []
    }

    private func buildGymContributionDays(using workouts: [GymWorkout], referenceDate: Date) -> [GymContributionDay] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: referenceDate)
        let recentDates = (0..<28).compactMap { offset -> Date? in
            calendar.date(byAdding: .day, value: -27 + offset, to: startOfToday)
        }
        let workoutCounts = workouts.reduce(into: [Date: Int]()) { result, workout in
            let day = calendar.startOfDay(for: workout.date)
            result[day, default: 0] += 1
        }

        return recentDates.map { date in
            let count = workoutCounts[date] ?? 0
            return GymContributionDay(date: date, workoutCount: count, didWorkout: count > 0)
        }
    }

    private func calculateCurrentStreak(using workouts: [GymWorkout], referenceDate: Date) -> Int {
        let calendar = Calendar.current
        let workoutDays = Set(workouts.map { calendar.startOfDay(for: $0.date) })
        var streak = 0
        var checkDate = calendar.startOfDay(for: referenceDate)

        if !workoutDays.contains(checkDate) {
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }

        while workoutDays.contains(checkDate) {
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }

        return streak
    }

    private func calculateLongestStreak(in workouts: [GymWorkout], referenceDate: Date) -> Int {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: referenceDate)
        let startDate = calendar.date(byAdding: .day, value: -27, to: startOfToday) ?? startOfToday
        let workoutDays = workouts
            .map { calendar.startOfDay(for: $0.date) }
            .filter { $0 >= startDate && $0 <= startOfToday }
        let uniqueSorted = Array(Set(workoutDays)).sorted()

        guard !uniqueSorted.isEmpty else { return 0 }
        var longest = 1
        var current = 1

        for index in 1..<uniqueSorted.count {
            let daysDiff = calendar.dateComponents([.day], from: uniqueSorted[index - 1], to: uniqueSorted[index]).day ?? 0
            if daysDiff == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }

        return longest
    }
}

// MARK: - Main Widget View Router
struct YearTrackerWidgetsEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryRectangular:
            rectangularView
        case .accessoryCircular:
            circularView
        case .accessoryInline:
            inlineView
        case .systemSmall:
            smallWidgetView
        case .systemMedium:
            mediumWidgetView
        case .systemLarge:
            largeWidgetView
        default:
            smallWidgetView
        }
    }
    
    // MARK: - Lock Screen Rectangular (Week Dots)
    private var rectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                ForEach(1...7, id: \.self) { day in
                    Circle()
                        .fill(day < entry.dayOfWeek ? Color.primary :
                              day == entry.dayOfWeek ? Color.primary : Color.primary.opacity(0.3))
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle()
                                .stroke(day == entry.dayOfWeek ? Color.primary : Color.clear, lineWidth: 1.5)
                                .scaleEffect(1.4)
                        )
                }
            }
            
            HStack {
                Text("WEEK \(entry.weekOfYear)")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                Text("•")
                    .foregroundColor(.secondary)
                Text("DAY \(entry.dayOfYear)")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Lock Screen Circular (Progress Ring)
    private var circularView: some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.3), lineWidth: 4)
            
            Circle()
                .trim(from: 0, to: entry.yearProgress)
                .stroke(Color.primary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 0) {
                Text(String(format: "%.0f", entry.yearProgress * 100))
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                Text("%")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Lock Screen Inline
    private var inlineView: some View {
        Text("Day \(entry.dayOfYear) of \(entry.totalDaysInYear) • \(String(format: "%.0f", entry.yearProgress * 100))%")
    }
    
    // MARK: - Home Screen Small Widget
    private var smallWidgetView: some View {
        VStack(spacing: 8) {
            Text("YEAR TRACKER")
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.2), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: entry.yearProgress)
                    .stroke(Color.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 2) {
                    Text(String(format: "%.1f", entry.yearProgress * 100))
                        .font(.system(size: 24, weight: .light, design: .rounded))
                    Text("%")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 80, height: 80)
            
            Text("Day \(entry.dayOfYear)")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Home Screen Medium Widget
    private var mediumWidgetView: some View {
        HStack(spacing: 16) {
            // Left side - Progress Ring
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.15), lineWidth: 10)
                    
                    Circle()
                        .trim(from: 0, to: entry.yearProgress)
                        .stroke(
                            LinearGradient(
                                colors: [Color.primary.opacity(0.7), Color.primary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 2) {
                        Text(String(format: "%.1f", entry.yearProgress * 100))
                            .font(.system(size: 28, weight: .light, design: .rounded))
                        Text("%")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
                .frame(width: 100, height: 100)
                
                Text("\(entry.currentYear)")
                    .font(.system(size: 14, weight: .light, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            
            // Right side - Stats
            VStack(alignment: .leading, spacing: 12) {
                Text("YEAR TRACKER")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.secondary)
                
                VStack(alignment: .leading, spacing: 8) {
                    MediumStatRow(icon: "checkmark.circle.fill", value: "\(entry.dayOfYear)", label: "days passed")
                    MediumStatRow(icon: "circle.dashed", value: "\(entry.totalDaysInYear - entry.dayOfYear)", label: "days left")
                    MediumStatRow(icon: "calendar", value: "Week \(entry.weekOfYear)", label: "of \(entry.totalWeeksInYear)")
                    MediumStatRow(icon: "clock", value: "\(entry.hoursLeftInYear)", label: "hours left")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Home Screen Large Widget
    private var largeWidgetView: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("YEAR TRACKER")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(3)
                        .foregroundColor(.secondary)
                    Text("\(entry.currentYear)")
                        .font(.system(size: 24, weight: .ultraLight))
                        .foregroundColor(.primary.opacity(0.8))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.1f%%", entry.yearProgress * 100))
                        .font(.system(size: 20, weight: .light, design: .rounded))
                    Text("COMPLETE")
                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 4)
            
            // Mini Grid - 12 rows x 31 columns (months view)
            MiniYearGrid(dayOfYear: entry.dayOfYear, totalDays: entry.totalDaysInYear)
            
            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.primary.opacity(0.15))
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.primary.opacity(0.9))
                        .frame(width: geo.size.width * entry.yearProgress)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 4)
            
            // Stats Row
            HStack(spacing: 0) {
                LargeStatItem(value: "\(entry.dayOfYear)", label: "PASSED", icon: "checkmark.circle")
                
                Divider()
                    .frame(height: 32)
                    .background(Color.primary.opacity(0.2))
                
                LargeStatItem(value: "\(entry.totalDaysInYear - entry.dayOfYear)", label: "REMAINING", icon: "circle.dashed")
                
                Divider()
                    .frame(height: 32)
                    .background(Color.primary.opacity(0.2))
                
                LargeStatItem(value: "\(entry.weekendsLeft)", label: "WEEKENDS", icon: "sun.max")
                
                Divider()
                    .frame(height: 32)
                    .background(Color.primary.opacity(0.2))
                
                LargeStatItem(value: "W\(entry.weekOfYear)", label: "CURRENT", icon: "calendar")
            }
            .padding(.horizontal, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Gym Contributions Widget View
struct GymContributionsWidgetView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(spacing: 12) {
            Text("GYM STREAKS")
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.secondary)

            GymContributionGrid(days: entry.gymContributionDays)
                .frame(height: 72)

            HStack(spacing: 8) {
                GymStatPill(value: "\(entry.gymWorkoutsLast28Days)", label: "WORKOUTS")
                GymStatPill(value: "\(entry.gymCurrentStreak)", label: "STREAK")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                Text("GYM CONTRIBUTIONS")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.secondary)

                GymContributionGrid(days: entry.gymContributionDays)
                    .frame(height: 84)

                HStack(spacing: 12) {
                    GymStatPill(value: "\(entry.gymWorkoutsLast28Days)", label: "LAST 28D")
                    GymStatPill(value: "\(entry.gymCurrentStreak)", label: "CURRENT")
                    GymStatPill(value: "\(entry.gymLongestStreak)", label: "LONGEST")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 8) {
                Text("TODAY")
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .tracking(2)
                    .foregroundColor(.secondary)

                Circle()
                    .fill(entry.gymContributionDays.last?.didWorkout == true ? Color.primary : Color.primary.opacity(0.2))
                    .frame(width: 52, height: 52)
                    .overlay(
                        Circle()
                            .stroke(Color.primary.opacity(0.4), lineWidth: 1)
                    )

                Text(entry.gymContributionDays.last?.didWorkout == true ? "DONE" : "REST")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct GymContributionGrid: View {
    let days: [GymContributionDay]

    private let columns = 4
    private let rows = 7

    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 3
            let availableWidth = geo.size.width - (spacing * CGFloat(columns - 1))
            let availableHeight = geo.size.height - (spacing * CGFloat(rows - 1))
            let cellSize = min(availableWidth / CGFloat(columns), availableHeight / CGFloat(rows))

            VStack(spacing: spacing) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<columns, id: \.self) { column in
                            let index = column * rows + row
                            if index < days.count {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(days[index].didWorkout ? Color.primary.opacity(0.85) : Color.primary.opacity(0.12))
                                    .frame(width: cellSize, height: cellSize)
                            } else {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.clear)
                                    .frame(width: cellSize, height: cellSize)
                            }
                        }
                    }
                }
            }
        }
    }
}

struct GymStatPill: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(.primary)
            Text(label)
                .font(.system(size: 7, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.primary.opacity(0.08))
        )
    }
}

// MARK: - Supporting Views

struct MediumStatRow: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .frame(width: 16)
            
            Text(value)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
            
            Text(label)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.secondary)
        }
    }
}

struct LargeStatItem: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.system(size: 16, weight: .medium, design: .monospaced))
            
            Text(label)
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct MiniYearGrid: View {
    let dayOfYear: Int
    let totalDays: Int
    
    private let columns = 31
    private let rows = 12
    
    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 2
            let availableWidth = geo.size.width - (spacing * CGFloat(columns - 1))
            let availableHeight = geo.size.height - (spacing * CGFloat(rows - 1))
            let dotSize = min(availableWidth / CGFloat(columns), availableHeight / CGFloat(rows))
            
            VStack(spacing: spacing) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<columns, id: \.self) { col in
                            let dayNumber = row * columns + col + 1
                            let isPast = dayNumber < dayOfYear
                            let isToday = dayNumber == dayOfYear
                            let isValid = dayNumber <= totalDays
                            
                            if isValid {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(dotColor(isPast: isPast, isToday: isToday))
                                    .frame(width: dotSize, height: dotSize)
                            } else {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(Color.clear)
                                    .frame(width: dotSize, height: dotSize)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func dotColor(isPast: Bool, isToday: Bool) -> Color {
        if isToday {
            return Color.primary
        } else if isPast {
            return Color.primary.opacity(0.6)
        } else {
            return Color.primary.opacity(0.12)
        }
    }
}

// MARK: - Week Progress Widget View
struct WeekProgressWidgetView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            weekCircularView
        case .accessoryRectangular:
            weekRectangularView
        case .systemSmall:
            weekSmallView
        default:
            weekSmallView
        }
    }
    
    private var weekCircularView: some View {
        let weekProgress = Double(entry.dayOfWeek - 1) / 7.0
        
        return ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.3), lineWidth: 4)
            
            Circle()
                .trim(from: 0, to: weekProgress)
                .stroke(Color.primary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 0) {
                Text("\(entry.dayOfWeek - 1)")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Text("/7")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var weekRectangularView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("WEEK \(entry.weekOfYear)")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
            
            HStack(spacing: 4) {
                ForEach(1...7, id: \.self) { day in
                    let dayName = dayInitial(for: day)
                    VStack(spacing: 2) {
                        Text(dayName)
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Circle()
                            .fill(day < entry.dayOfWeek ? Color.primary :
                                  day == entry.dayOfWeek ? Color.primary : Color.primary.opacity(0.2))
                            .frame(width: 10, height: 10)
                    }
                }
            }
        }
    }
    
    private var weekSmallView: some View {
        let weekProgress = Double(entry.dayOfWeek - 1) / 7.0
        
        return VStack(spacing: 12) {
            Text("WEEK \(entry.weekOfYear)")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.15), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: weekProgress)
                    .stroke(Color.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 2) {
                    Text("\(entry.dayOfWeek - 1)")
                        .font(.system(size: 28, weight: .light, design: .rounded))
                    Text("of 7")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 80, height: 80)
            
            // Week day dots
            HStack(spacing: 6) {
                ForEach(1...7, id: \.self) { day in
                    Circle()
                        .fill(day < entry.dayOfWeek ? Color.primary.opacity(0.8) :
                              day == entry.dayOfWeek ? Color.primary : Color.primary.opacity(0.2))
                        .frame(width: 8, height: 8)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func dayInitial(for weekday: Int) -> String {
        switch weekday {
        case 1: return "S"
        case 2: return "M"
        case 3: return "T"
        case 4: return "W"
        case 5: return "T"
        case 6: return "F"
        case 7: return "S"
        default: return ""
        }
    }
}

// MARK: - Month Progress Widget View
struct MonthProgressWidgetView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            monthCircularView
        case .accessoryRectangular:
            monthRectangularView
        case .systemSmall:
            monthSmallView
        default:
            monthSmallView
        }
    }
    
    private var monthCircularView: some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.3), lineWidth: 4)
            
            Circle()
                .trim(from: 0, to: entry.monthProgress)
                .stroke(Color.primary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 0) {
                Text("\(entry.dayOfMonth)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Text("/\(entry.daysInCurrentMonth)")
                    .font(.system(size: 7, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var monthRectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(entry.currentMonth)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                Spacer()
                Text("\(Int(entry.monthProgress * 100))%")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.primary.opacity(0.2))
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.primary)
                        .frame(width: geo.size.width * entry.monthProgress)
                }
            }
            .frame(height: 6)
            
            Text("Day \(entry.dayOfMonth) of \(entry.daysInCurrentMonth)")
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(.secondary)
        }
    }
    
    private var monthSmallView: some View {
        VStack(spacing: 10) {
            Text(entry.currentMonth)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.15), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: entry.monthProgress)
                    .stroke(Color.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 2) {
                    Text("\(entry.dayOfMonth)")
                        .font(.system(size: 26, weight: .light, design: .rounded))
                    Text("of \(entry.daysInCurrentMonth)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 80, height: 80)
            
            Text("\(Int(entry.monthProgress * 100))% complete")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Quarter Progress Widget View
struct QuarterProgressWidgetView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            quarterCircularView
        case .accessoryRectangular:
            quarterRectangularView
        case .systemSmall:
            quarterSmallView
        default:
            quarterSmallView
        }
    }
    
    private var quarterCircularView: some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.3), lineWidth: 4)
            
            Circle()
                .trim(from: 0, to: entry.quarterProgress)
                .stroke(Color.primary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 0) {
                Text("Q\(entry.currentQuarter)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Text("\(Int(entry.quarterProgress * 100))%")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var quarterRectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Q\(entry.currentQuarter) • \(entry.currentYear)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                Spacer()
                Text("\(Int(entry.quarterProgress * 100))%")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            
            // Quarter blocks
            HStack(spacing: 4) {
                ForEach(1...4, id: \.self) { quarter in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(quarter < entry.currentQuarter ? Color.primary.opacity(0.8) :
                              quarter == entry.currentQuarter ? Color.primary.opacity(entry.quarterProgress) : Color.primary.opacity(0.15))
                        .frame(height: 8)
                }
            }
            
            Text("\(entry.currentMonth)")
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(.secondary)
        }
    }
    
    private var quarterSmallView: some View {
        VStack(spacing: 10) {
            Text("QUARTER \(entry.currentQuarter)")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.15), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: entry.quarterProgress)
                    .stroke(Color.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 2) {
                    Text("Q\(entry.currentQuarter)")
                        .font(.system(size: 24, weight: .light, design: .rounded))
                    Text("\(Int(entry.quarterProgress * 100))%")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 80, height: 80)
            
            // Quarter blocks indicator
            HStack(spacing: 6) {
                ForEach(1...4, id: \.self) { quarter in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(quarter < entry.currentQuarter ? Color.primary.opacity(0.8) :
                              quarter == entry.currentQuarter ? Color.primary : Color.primary.opacity(0.15))
                        .frame(width: 24, height: 6)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Countdown Widget View
struct CountdownWidgetView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    private var daysUntilEndOfYear: Int {
        entry.totalDaysInYear - entry.dayOfYear
    }
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            countdownCircularView
        case .accessoryRectangular:
            countdownRectangularView
        case .systemSmall:
            countdownSmallView
        default:
            countdownSmallView
        }
    }
    
    private var countdownCircularView: some View {
        VStack(spacing: 0) {
            Text("\(daysUntilEndOfYear)")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
            Text("LEFT")
                .font(.system(size: 8, weight: .medium))
                .foregroundColor(.secondary)
        }
    }
    
    private var countdownRectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("YEAR END")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                Spacer()
                Image(systemName: "clock")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("\(daysUntilEndOfYear)")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                Text("days remaining")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var countdownSmallView: some View {
        VStack(spacing: 12) {
            Text("COUNTDOWN")
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundColor(.secondary)
            
            Text("\(daysUntilEndOfYear)")
                .font(.system(size: 52, weight: .ultraLight, design: .rounded))
            
            Text("DAYS LEFT")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
            
            // Mini stats
            HStack(spacing: 16) {
                VStack(spacing: 2) {
                    Text("\(entry.weekendsLeft)")
                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                    Text("WKND")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 2) {
                    Text("\(entry.hoursLeftInYear)")
                        .font(.system(size: 14, weight: .medium, design: .monospaced))
                    Text("HRS")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Stats Widget View
struct StatsWidgetView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .accessoryRectangular:
            statsRectangularView
        case .systemSmall:
            statsSmallView
        case .systemMedium:
            statsMediumView
        default:
            statsSmallView
        }
    }
    
    private var statsRectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("DAY \(entry.dayOfYear) OF \(entry.totalDaysInYear)")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
            
            HStack(spacing: 8) {
                HStack(spacing: 2) {
                    Image(systemName: "sun.max")
                        .font(.system(size: 9))
                    Text("\(entry.weekendsLeft) wknd")
                        .font(.system(size: 10))
                }
                
                HStack(spacing: 2) {
                    Image(systemName: "briefcase")
                        .font(.system(size: 9))
                    Text("\(entry.weekdaysLeft) days")
                        .font(.system(size: 10))
                }
            }
            .foregroundColor(.secondary)
        }
    }
    
    private var statsSmallView: some View {
        VStack(spacing: 8) {
            Text("\(entry.currentYear)")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(.secondary)
            
            Spacer()
            
            VStack(spacing: 16) {
                StatMiniCard(value: "\(entry.totalDaysInYear - entry.dayOfYear)", label: "DAYS LEFT", small: false)
                
                HStack(spacing: 12) {
                    StatMiniCard(value: "\(entry.weekendsLeft)", label: "WKND", small: true)
                    StatMiniCard(value: "W\(entry.weekOfYear)", label: "WEEK", small: true)
                }
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var statsMediumView: some View {
        HStack(spacing: 0) {
            // Left - Big number
            VStack(spacing: 4) {
                Text("\(entry.totalDaysInYear - entry.dayOfYear)")
                    .font(.system(size: 48, weight: .ultraLight, design: .rounded))
                Text("DAYS LEFT IN \(entry.currentYear)")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 80)
                .background(Color.primary.opacity(0.1))
            
            // Right - Stats grid
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    MiniStatBox(value: "\(entry.weekendsLeft)", label: "WEEKENDS")
                    MiniStatBox(value: "\(entry.weekdaysLeft)", label: "WEEKDAYS")
                }
                HStack(spacing: 16) {
                    MiniStatBox(value: "W\(entry.weekOfYear)", label: "CURRENT")
                    MiniStatBox(value: "Q\(entry.currentQuarter)", label: "QUARTER")
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct StatMiniCard: View {
    let value: String
    let label: String
    let small: Bool
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: small ? 18 : 28, weight: .light, design: .monospaced))
            Text(label)
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
        }
    }
}

struct MiniStatBox: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 16, weight: .medium, design: .monospaced))
            Text(label)
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
        }
        .frame(width: 60)
    }
}

// MARK: - Widget Configurations

struct YearTrackerWidgets: Widget {
    let kind: String = "YearTrackerWidgets"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                YearTrackerWidgetsEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                YearTrackerWidgetsEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Year Progress")
        .description("Track your progress through the year with a beautiful visualization.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryRectangular,
            .accessoryCircular,
            .accessoryInline
        ])
    }
}

struct WeekProgressWidget: Widget {
    let kind: String = "WeekProgressWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                WeekProgressWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                WeekProgressWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Week Progress")
        .description("Track your progress through the current week.")
        .supportedFamilies([
            .systemSmall,
            .accessoryRectangular,
            .accessoryCircular
        ])
    }
}

struct MonthProgressWidget: Widget {
    let kind: String = "MonthProgressWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                MonthProgressWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                MonthProgressWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Month Progress")
        .description("Track your progress through the current month.")
        .supportedFamilies([
            .systemSmall,
            .accessoryRectangular,
            .accessoryCircular
        ])
    }
}

struct QuarterProgressWidget: Widget {
    let kind: String = "QuarterProgressWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                QuarterProgressWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                QuarterProgressWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Quarter Progress")
        .description("Track your progress through the current quarter.")
        .supportedFamilies([
            .systemSmall,
            .accessoryRectangular,
            .accessoryCircular
        ])
    }
}

struct CountdownWidget: Widget {
    let kind: String = "CountdownWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                CountdownWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                CountdownWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Year Countdown")
        .description("Count down the days remaining in the year.")
        .supportedFamilies([
            .systemSmall,
            .accessoryRectangular,
            .accessoryCircular
        ])
    }
}

struct StatsWidget: Widget {
    let kind: String = "StatsWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                StatsWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                StatsWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Quick Stats")
        .description("View key statistics at a glance.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryRectangular
        ])
    }
}

struct GymContributionsWidget: Widget {
    let kind: String = "GymContributionsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                GymContributionsWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                GymContributionsWidgetView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("Gym Contributions")
        .description("Visualize your gym consistency over the last 4 weeks.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium
        ])
    }
}

// MARK: - =====================================================
// MARK: - DEDICATED LOCK SCREEN WIDGETS
// MARK: - =====================================================

// MARK: - Lock Screen: Days Remaining (Circular)
struct LockScreenDaysLeftView: View {
    var entry: Provider.Entry
    
    private var daysLeft: Int {
        entry.totalDaysInYear - entry.dayOfYear
    }
    
    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.primary.opacity(0.2), lineWidth: 3)
            
            // Progress arc (inverted - shows remaining)
            Circle()
                .trim(from: 0, to: 1 - entry.yearProgress)
                .stroke(Color.primary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: -2) {
                Text("\(daysLeft)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Text("left")
                    .font(.system(size: 8, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct LockScreenDaysLeftWidget: Widget {
    let kind: String = "LockScreenDaysLeftWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenDaysLeftView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenDaysLeftView(entry: entry)
            }
        }
        .configurationDisplayName("Days Remaining")
        .description("Shows days left in the year with a countdown ring.")
        .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - Lock Screen: Day Counter (Circular)
struct LockScreenDayCounterView: View {
    var entry: Provider.Entry
    
    var body: some View {
        ZStack {
            // Outer decorative ring
            Circle()
                .stroke(Color.primary.opacity(0.15), lineWidth: 2)
            
            // Inner content
            VStack(spacing: 0) {
                Text("DAY")
                    .font(.system(size: 8, weight: .semibold, design: .monospaced))
                    .foregroundColor(.secondary)
                Text("\(entry.dayOfYear)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
            }
        }
    }
}

struct LockScreenDayCounterWidget: Widget {
    let kind: String = "LockScreenDayCounterWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenDayCounterView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenDayCounterView(entry: entry)
            }
        }
        .configurationDisplayName("Day Number")
        .description("Shows the current day number of the year.")
        .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - Lock Screen: Mini Progress Bar (Rectangular)
struct LockScreenProgressBarView: View {
    var entry: Provider.Entry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Top row: Year and percentage
            HStack {
                Text("\(entry.currentYear)")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                Spacer()
                Text("\(Int(entry.yearProgress * 100))%")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.primary.opacity(0.2))
                    
                    // Fill
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.primary)
                        .frame(width: max(geo.size.width * entry.yearProgress, 4))
                }
            }
            .frame(height: 8)
            
            // Bottom row: Days info
            HStack {
                Text("Day \(entry.dayOfYear)")
                    .font(.system(size: 10, weight: .medium))
                Spacer()
                Text("\(entry.totalDaysInYear - entry.dayOfYear) remaining")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct LockScreenProgressBarWidget: Widget {
    let kind: String = "LockScreenProgressBarWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenProgressBarView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenProgressBarView(entry: entry)
            }
        }
        .configurationDisplayName("Year Progress Bar")
        .description("Visual progress bar showing year completion.")
        .supportedFamilies([.accessoryRectangular])
    }
}

// MARK: - Lock Screen: Calendar Day (Rectangular)
struct LockScreenCalendarDayView: View {
    var entry: Provider.Entry
    
    var body: some View {
        HStack(spacing: 12) {
            // Calendar icon style
            VStack(spacing: 2) {
                Text(entry.currentMonth.prefix(3))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                Text("\(entry.dayOfMonth)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
            }
            .frame(width: 44)
            
            // Divider
            Rectangle()
                .fill(Color.primary.opacity(0.3))
                .frame(width: 1)
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text("Day \(entry.dayOfYear) of \(entry.totalDaysInYear)")
                    .font(.system(size: 11, weight: .semibold))
                Text("Week \(entry.weekOfYear) • Q\(entry.currentQuarter)")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct LockScreenCalendarDayWidget: Widget {
    let kind: String = "LockScreenCalendarDayWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenCalendarDayView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenCalendarDayView(entry: entry)
            }
        }
        .configurationDisplayName("Calendar Day")
        .description("Shows today's date in a calendar style.")
        .supportedFamilies([.accessoryRectangular])
    }
}

// MARK: - Lock Screen: Week Dots Enhanced (Rectangular)
struct LockScreenWeekDotsView: View {
    var entry: Provider.Entry
    
    private let dayNames = ["S", "M", "T", "W", "T", "F", "S"]
    
    var body: some View {
        VStack(spacing: 6) {
            // Week header with number
            HStack {
                Text("WEEK \(entry.weekOfYear)")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                Spacer()
                Text("\(entry.currentMonth.prefix(3))")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary)
            }
            
            // Day dots with labels
            HStack(spacing: 0) {
                ForEach(1...7, id: \.self) { day in
                    VStack(spacing: 4) {
                        Text(dayNames[day - 1])
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(day == entry.dayOfWeek ? .primary : .secondary)
                        
                        ZStack {
                            Circle()
                                .fill(dayFill(for: day))
                                .frame(width: 14, height: 14)
                            
                            if day == entry.dayOfWeek {
                                Circle()
                                    .stroke(Color.primary, lineWidth: 1.5)
                                    .frame(width: 18, height: 18)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
    
    private func dayFill(for day: Int) -> Color {
        if day < entry.dayOfWeek {
            return Color.primary.opacity(0.8)
        } else if day == entry.dayOfWeek {
            return Color.primary
        } else {
            return Color.primary.opacity(0.15)
        }
    }
}

struct LockScreenWeekDotsWidget: Widget {
    let kind: String = "LockScreenWeekDotsWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenWeekDotsView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenWeekDotsView(entry: entry)
            }
        }
        .configurationDisplayName("Week Dots")
        .description("Visual week progress with day labels.")
        .supportedFamilies([.accessoryRectangular])
    }
}

// MARK: - Lock Screen: Percentage Ring (Circular)
struct LockScreenPercentageRingView: View {
    var entry: Provider.Entry
    
    var body: some View {
        ZStack {
            // Background ring with tick marks effect
            Circle()
                .stroke(Color.primary.opacity(0.2), lineWidth: 4)
            
            // Gradient progress ring
            Circle()
                .trim(from: 0, to: entry.yearProgress)
                .stroke(
                    AngularGradient(
                        colors: [Color.primary.opacity(0.5), Color.primary],
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360 * entry.yearProgress)
                    ),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            
            // Percentage text
            VStack(spacing: -1) {
                Text("\(Int(entry.yearProgress * 100))")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                Text("%")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct LockScreenPercentageRingWidget: Widget {
    let kind: String = "LockScreenPercentageRingWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenPercentageRingView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenPercentageRingView(entry: entry)
            }
        }
        .configurationDisplayName("Percentage Ring")
        .description("Year progress shown as a percentage ring.")
        .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - Lock Screen: Minimal Counter (Inline)
struct LockScreenMinimalCounterView: View {
    var entry: Provider.Entry
    
    var body: some View {
        Text("📅 Day \(entry.dayOfYear) • \(entry.totalDaysInYear - entry.dayOfYear) left")
    }
}

struct LockScreenMinimalCounterWidget: Widget {
    let kind: String = "LockScreenMinimalCounterWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenMinimalCounterView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenMinimalCounterView(entry: entry)
            }
        }
        .configurationDisplayName("Minimal Counter")
        .description("Simple inline day counter.")
        .supportedFamilies([.accessoryInline])
    }
}

// MARK: - Lock Screen: Month Ring (Circular)
struct LockScreenMonthRingView: View {
    var entry: Provider.Entry
    
    var body: some View {
        ZStack {
            // Background
            Circle()
                .stroke(Color.primary.opacity(0.2), lineWidth: 3)
            
            // Month progress
            Circle()
                .trim(from: 0, to: entry.monthProgress)
                .stroke(Color.primary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: -1) {
                Text(String(entry.currentMonth.prefix(3)))
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                Text("\(entry.dayOfMonth)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            }
        }
    }
}

struct LockScreenMonthRingWidget: Widget {
    let kind: String = "LockScreenMonthRingWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenMonthRingView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenMonthRingView(entry: entry)
            }
        }
        .configurationDisplayName("Month Progress")
        .description("Current month progress ring.")
        .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - Lock Screen: Year Grid Mini (Rectangular)
struct LockScreenYearGridView: View {
    var entry: Provider.Entry
    
    private let columns = 12
    private let rows = 5
    
    var body: some View {
        VStack(spacing: 4) {
            // Header
            HStack {
                Text("\(entry.currentYear)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                Spacer()
                Text("\(Int(entry.yearProgress * 100))%")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
            }
            
            // Mini grid (60 blocks representing ~6 days each)
            VStack(spacing: 2) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 2) {
                        ForEach(0..<columns, id: \.self) { col in
                            let blockIndex = row * columns + col
                            let blockDayStart = blockIndex * 6 + 1
                            let isPast = blockDayStart <= entry.dayOfYear
                            let isCurrent = blockDayStart <= entry.dayOfYear && blockDayStart + 6 > entry.dayOfYear
                            
                            RoundedRectangle(cornerRadius: 1)
                                .fill(blockColor(isPast: isPast, isCurrent: isCurrent))
                                .frame(height: 6)
                        }
                    }
                }
            }
        }
    }
    
    private func blockColor(isPast: Bool, isCurrent: Bool) -> Color {
        if isCurrent {
            return Color.primary
        } else if isPast {
            return Color.primary.opacity(0.7)
        } else {
            return Color.primary.opacity(0.15)
        }
    }
}

struct LockScreenYearGridWidget: Widget {
    let kind: String = "LockScreenYearGridWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenYearGridView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenYearGridView(entry: entry)
            }
        }
        .configurationDisplayName("Year Grid Mini")
        .description("Mini year grid visualization.")
        .supportedFamilies([.accessoryRectangular])
    }
}

// MARK: - Lock Screen: Quarter Blocks (Rectangular)
struct LockScreenQuarterBlocksView: View {
    var entry: Provider.Entry
    
    var body: some View {
        VStack(spacing: 6) {
            // Quarter label
            HStack {
                Text("Q\(entry.currentQuarter) • \(entry.currentYear)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                Spacer()
                Text("\(Int(entry.quarterProgress * 100))%")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            // Quarter blocks
            HStack(spacing: 6) {
                ForEach(1...4, id: \.self) { quarter in
                    VStack(spacing: 3) {
                        // Block
                        RoundedRectangle(cornerRadius: 3)
                            .fill(quarterFill(for: quarter))
                            .frame(height: 18)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3)
                                    .stroke(quarter == entry.currentQuarter ? Color.primary : Color.clear, lineWidth: 1.5)
                            )
                        
                        // Label
                        Text("Q\(quarter)")
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(quarter == entry.currentQuarter ? .primary : .secondary)
                    }
                }
            }
        }
    }
    
    private func quarterFill(for quarter: Int) -> Color {
        if quarter < entry.currentQuarter {
            return Color.primary.opacity(0.8)
        } else if quarter == entry.currentQuarter {
            // Partially filled based on quarter progress
            return Color.primary.opacity(0.4 + (entry.quarterProgress * 0.5))
        } else {
            return Color.primary.opacity(0.1)
        }
    }
}

struct LockScreenQuarterBlocksWidget: Widget {
    let kind: String = "LockScreenQuarterBlocksWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                LockScreenQuarterBlocksView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                LockScreenQuarterBlocksView(entry: entry)
            }
        }
        .configurationDisplayName("Quarter Blocks")
        .description("Visual quarter progress with blocks.")
        .supportedFamilies([.accessoryRectangular])
    }
}

// MARK: - Previews
#Preview(as: .systemSmall) {
    YearTrackerWidgets()
} timeline: {
    YearTrackerEntry(
        date: .now,
        dayOfYear: 2,
        totalDaysInYear: 365,
        dayOfWeek: 5,
        weekOfYear: 1,
        totalWeeksInYear: 52,
        yearProgress: 0.005,
        monthProgress: 0.065,
        quarterProgress: 0.02,
        currentMonth: "JANUARY",
        currentMonthNumber: 1,
        currentQuarter: 1,
        daysInCurrentMonth: 31,
        dayOfMonth: 2,
        weekdaysLeft: 261,
        weekendsLeft: 52,
        hoursLeftInYear: 8712,
        currentYear: 2026,
        gymContributionDays: GymContributionPreview.days,
        gymWorkoutsLast28Days: 12,
        gymCurrentStreak: 3,
        gymLongestStreak: 5
    )
}

#Preview(as: .systemMedium) {
    YearTrackerWidgets()
} timeline: {
    YearTrackerEntry(
        date: .now,
        dayOfYear: 2,
        totalDaysInYear: 365,
        dayOfWeek: 5,
        weekOfYear: 1,
        totalWeeksInYear: 52,
        yearProgress: 0.005,
        monthProgress: 0.065,
        quarterProgress: 0.02,
        currentMonth: "JANUARY",
        currentMonthNumber: 1,
        currentQuarter: 1,
        daysInCurrentMonth: 31,
        dayOfMonth: 2,
        weekdaysLeft: 261,
        weekendsLeft: 52,
        hoursLeftInYear: 8712,
        currentYear: 2026,
        gymContributionDays: GymContributionPreview.days,
        gymWorkoutsLast28Days: 12,
        gymCurrentStreak: 3,
        gymLongestStreak: 5
    )
}

#Preview(as: .systemLarge) {
    YearTrackerWidgets()
} timeline: {
    YearTrackerEntry(
        date: .now,
        dayOfYear: 2,
        totalDaysInYear: 365,
        dayOfWeek: 5,
        weekOfYear: 1,
        totalWeeksInYear: 52,
        yearProgress: 0.005,
        monthProgress: 0.065,
        quarterProgress: 0.02,
        currentMonth: "JANUARY",
        currentMonthNumber: 1,
        currentQuarter: 1,
        daysInCurrentMonth: 31,
        dayOfMonth: 2,
        weekdaysLeft: 261,
        weekendsLeft: 52,
        hoursLeftInYear: 8712,
        currentYear: 2026,
        gymContributionDays: GymContributionPreview.days,
        gymWorkoutsLast28Days: 12,
        gymCurrentStreak: 3,
        gymLongestStreak: 5
    )
}

#Preview(as: .accessoryRectangular) {
    YearTrackerWidgets()
} timeline: {
    YearTrackerEntry(
        date: .now,
        dayOfYear: 2,
        totalDaysInYear: 365,
        dayOfWeek: 5,
        weekOfYear: 1,
        totalWeeksInYear: 52,
        yearProgress: 0.005,
        monthProgress: 0.065,
        quarterProgress: 0.02,
        currentMonth: "JANUARY",
        currentMonthNumber: 1,
        currentQuarter: 1,
        daysInCurrentMonth: 31,
        dayOfMonth: 2,
        weekdaysLeft: 261,
        weekendsLeft: 52,
        hoursLeftInYear: 8712,
        currentYear: 2026,
        gymContributionDays: GymContributionPreview.days,
        gymWorkoutsLast28Days: 12,
        gymCurrentStreak: 3,
        gymLongestStreak: 5
    )
}

#Preview(as: .accessoryCircular) {
    WeekProgressWidget()
} timeline: {
    YearTrackerEntry(
        date: .now,
        dayOfYear: 2,
        totalDaysInYear: 365,
        dayOfWeek: 5,
        weekOfYear: 1,
        totalWeeksInYear: 52,
        yearProgress: 0.005,
        monthProgress: 0.065,
        quarterProgress: 0.02,
        currentMonth: "JANUARY",
        currentMonthNumber: 1,
        currentQuarter: 1,
        daysInCurrentMonth: 31,
        dayOfMonth: 2,
        weekdaysLeft: 261,
        weekendsLeft: 52,
        hoursLeftInYear: 8712,
        currentYear: 2026,
        gymContributionDays: GymContributionPreview.days,
        gymWorkoutsLast28Days: 12,
        gymCurrentStreak: 3,
        gymLongestStreak: 5
    )
}

#Preview(as: .systemSmall) {
    GymContributionsWidget()
} timeline: {
    YearTrackerEntry(
        date: .now,
        dayOfYear: 2,
        totalDaysInYear: 365,
        dayOfWeek: 5,
        weekOfYear: 1,
        totalWeeksInYear: 52,
        yearProgress: 0.005,
        monthProgress: 0.065,
        quarterProgress: 0.02,
        currentMonth: "JANUARY",
        currentMonthNumber: 1,
        currentQuarter: 1,
        daysInCurrentMonth: 31,
        dayOfMonth: 2,
        weekdaysLeft: 261,
        weekendsLeft: 52,
        hoursLeftInYear: 8712,
        currentYear: 2026,
        gymContributionDays: GymContributionPreview.days,
        gymWorkoutsLast28Days: 12,
        gymCurrentStreak: 3,
        gymLongestStreak: 5
    )
}

#Preview(as: .systemMedium) {
    GymContributionsWidget()
} timeline: {
    YearTrackerEntry(
        date: .now,
        dayOfYear: 2,
        totalDaysInYear: 365,
        dayOfWeek: 5,
        weekOfYear: 1,
        totalWeeksInYear: 52,
        yearProgress: 0.005,
        monthProgress: 0.065,
        quarterProgress: 0.02,
        currentMonth: "JANUARY",
        currentMonthNumber: 1,
        currentQuarter: 1,
        daysInCurrentMonth: 31,
        dayOfMonth: 2,
        weekdaysLeft: 261,
        weekendsLeft: 52,
        hoursLeftInYear: 8712,
        currentYear: 2026,
        gymContributionDays: GymContributionPreview.days,
        gymWorkoutsLast28Days: 12,
        gymCurrentStreak: 3,
        gymLongestStreak: 5
    )
}

struct GymContributionPreview {
    static let days: [GymContributionDay] = {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        return (0..<28).compactMap { offset in
            let date = calendar.date(byAdding: .day, value: -27 + offset, to: startOfToday) ?? startOfToday
            let didWorkout = offset % 3 != 0
            return GymContributionDay(date: date, workoutCount: didWorkout ? 1 : 0, didWorkout: didWorkout)
        }
    }()
}
