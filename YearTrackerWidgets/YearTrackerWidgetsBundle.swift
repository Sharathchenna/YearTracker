//
//  YearTrackerWidgetsBundle.swift
//  YearTrackerWidgets
//
//  Created by Sharath Chenna on 01/01/26.
//

import WidgetKit
import SwiftUI

@main
struct YearTrackerWidgetsBundle: WidgetBundle {
    var body: some Widget {
        // Home Screen Widgets
        YearTrackerWidgets()
        WeekProgressWidget()
        MonthProgressWidget()
        QuarterProgressWidget()
        CountdownWidget()
        StatsWidget()
        GymContributionsWidget()
        
        // Lock Screen Widgets (Group 1)
        LockScreenDaysLeftWidget()
        LockScreenDayCounterWidget()
        LockScreenProgressBarWidget()
        LockScreenCalendarDayWidget()
        
        // Additional widgets using extra bundle
        ExtraWidgetsBundle().body
    }
}

// Extra bundle for additional widgets (WidgetBundle has a 10 widget limit)
struct ExtraWidgetsBundle: WidgetBundle {
    var body: some Widget {
        // Lock Screen Widgets (Group 2)
        LockScreenWeekDotsWidget()
        LockScreenPercentageRingWidget()
        LockScreenMinimalCounterWidget()
        LockScreenMonthRingWidget()
        LockScreenYearGridWidget()
        LockScreenQuarterBlocksWidget()
    }
}
