//
//  Github_WidgetBundle.swift
//  Github-Widget
//
//  Created by Sharath Chenna on 30/01/26.
//

import WidgetKit
import SwiftUI

@main
struct Github_WidgetBundle: WidgetBundle {
    var body: some Widget {
        Github_Widget()
        Github_WidgetControl()
        Github_WidgetLiveActivity()
    }
}
