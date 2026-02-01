//
//  SharedDefaults.swift
//  YearTrackerWidgets
//
//  Created by Sharath Chenna on 30/01/26.
//

import Foundation

enum SharedDefaults {
    static let appGroupID = "sharathchenna.YearTracker.Github-Widget"

    static var suite: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }
}