//
//  Github_WidgetLiveActivity.swift
//  Github-Widget
//
//  Created by Sharath Chenna on 30/01/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct Github_WidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct Github_WidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: Github_WidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension Github_WidgetAttributes {
    fileprivate static var preview: Github_WidgetAttributes {
        Github_WidgetAttributes(name: "World")
    }
}

extension Github_WidgetAttributes.ContentState {
    fileprivate static var smiley: Github_WidgetAttributes.ContentState {
        Github_WidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: Github_WidgetAttributes.ContentState {
         Github_WidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: Github_WidgetAttributes.preview) {
   Github_WidgetLiveActivity()
} contentStates: {
    Github_WidgetAttributes.ContentState.smiley
    Github_WidgetAttributes.ContentState.starEyes
}
