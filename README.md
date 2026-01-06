# YearTracker

<div align="center">

![YearTracker Logo](YearTracker_Logo.png)

**A premium iOS app for visualizing your year's progress with stunning minimalist design.**

[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS%2017+-blue.svg)](https://developer.apple.com/ios/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-5.0-purple.svg)](https://developer.apple.com/xcode/swiftui/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

## ✨ Features

### 📅 Year Progress Visualization
A beautiful dot-grid displaying all 365 (or 366) days of the year. Watch as each day fills in, giving you a powerful visual reminder of time's passage and the importance of each day.

- **20-column grid layout** with responsive sizing
- **Today indicator** with subtle glow effect
- **Real-time progress bar** showing exact year completion percentage
- Days passed, remaining, and completion stats at a glance

### 📊 Statistics Dashboard
Comprehensive year statistics including:
- **Year Progress Ring** - Animated circular progress indicator
- Current week of year
- Current month display
- Days passed and remaining
- Beautiful card-based layout

### 🏋️ Gym Tracker
Track your workout consistency throughout the year:
- **Daily workout logging** with multiple workout types (Gym, Cardio, Yoga, Sports, Home, Other)
- **Weekly progress visualization** with day-by-day dot indicators
- **Monthly calendar grid** showing workout days
- **Streak tracking** - Current streak and longest streak
- **Year consistency rate** - Percentage of days worked out
- **Customizable weekly targets** (1-7 workouts per week)
- Duration tracking and notes for each workout

### 🎯 Goals & Milestones
A complete goal-setting system to help you achieve your 2026 vision:
- **Year Theme** - Set a guiding word/phrase for your year
- **Goal Categories** - Personal, Health, Career, Financial, Learning, Relationships, Creative
- **Priority Levels** - Low, Medium, High with visual indicators
- **Milestones** - Break goals into trackable checkpoints
- **Progress Tracking** - Automatic calculation based on milestone completion
- **Deadline Management** - Optional target dates with countdown
- **Beautiful goal cards** with category-colored accents

### 🔐 Face ID Security
Privacy-first design with biometric authentication:
- **Face ID-only unlock** (no passcode fallback)
- **Auto-lock on background** - App locks when minimized
- **Elegant lock screen** with animated Face ID prompt

### 📱 Widgets (16+ Widgets!)

#### Home Screen Widgets
- **Year Progress Widget** (Small, Medium, Large) - Year completion with dot grid
- **Week Progress Widget** - Current week progress
- **Month Progress Widget** - Current month status
- **Quarter Progress Widget** - Quarterly tracking
- **Countdown Widget** - Days remaining in year
- **Stats Widget** - Key statistics overview

#### Lock Screen Widgets
- **Days Left** - Simple remaining days counter
- **Day Counter** - Current day number
- **Progress Bar** - Minimal linear progress
- **Calendar Day** - Current date display
- **Week Dots** - Visual week progress
- **Percentage Ring** - Circular progress
- **Minimal Counter** - Ultra-minimal day display
- **Month Ring** - Monthly progress circle
- **Year Grid** - Mini year visualization
- **Quarter Blocks** - Quarter progress bars

---

## 🖼️ Design Philosophy

YearTracker embodies a **luxury minimalist** aesthetic:

- **Pure black background** (#000000) for true OLED black
- **Monochromatic palette** with subtle white opacity variations
- **Monospaced typography** for a technical, precise feel
- **Generous spacing** and breathing room
- **Subtle glassmorphism** on cards and buttons
- **Smooth animations** throughout the interface
- **SF Symbols** for consistent iconography

---

## 🏗️ Architecture

### Project Structure
```
YearTracker/
├── YearTracker/
│   ├── YearTrackerApp.swift         # App entry point with Face ID integration
│   ├── ContentView.swift            # Root view with Color extension
│   ├── Info.plist                   # App configuration
│   ├── Models/
│   │   ├── Goal.swift               # Goal, Milestone, and enums
│   │   ├── GoalStore.swift          # Goal persistence and state
│   │   ├── Workout.swift            # Workout model and types
│   │   └── WorkoutStore.swift       # Workout persistence and stats
│   ├── Views/
│   │   ├── MainTabView.swift        # Custom minimal tab bar
│   │   ├── LockScreenView.swift     # Face ID lock screen
│   │   ├── Screens/
│   │   │   ├── YearGridView.swift   # Main year visualization
│   │   │   ├── StatsView.swift      # Statistics dashboard
│   │   │   ├── GymView.swift        # Workout tracker
│   │   │   ├── GoalsView.swift      # Goals list
│   │   │   ├── GoalDetailView.swift # Goal detail with milestones
│   │   │   ├── AddGoalView.swift    # New goal creation
│   │   │   ├── YearThemeEditorView.swift  # Year theme selector
│   │   │   └── SettingsView.swift   # App settings
│   │   └── Sheets/
│   │       └── LogWorkoutSheet.swift # Workout logging modal
│   └── Utilities/
│       └── BiometricAuthManager.swift # Face ID authentication
├── YearTrackerWidgets/
│   ├── YearTrackerWidgets.swift     # All widget implementations
│   ├── YearTrackerWidgetsBundle.swift # Widget bundle registration
│   └── YearTrackerWidgetsControl.swift # Widget controls
└── YearTracker.xcodeproj/
```

### Key Technologies
- **SwiftUI** - Declarative UI framework
- **WidgetKit** - Home & Lock screen widgets
- **LocalAuthentication** - Face ID integration
- **Combine** - Reactive state management
- **UserDefaults** - Local data persistence
- **Calendar API** - Date calculations

### Data Models

#### Goal
```swift
struct Goal: Identifiable, Codable {
    var id: UUID
    var title: String
    var description: String
    var category: GoalCategory      // 7 categories
    var priority: GoalPriority      // Low, Medium, High
    var targetDate: Date?
    var createdDate: Date
    var completedDate: Date?
    var progress: Double            // 0.0 to 1.0
    var milestones: [Milestone]
    var isCompleted: Bool
    var yearTheme: String?
}
```

#### Workout
```swift
struct Workout: Identifiable, Codable {
    var id: UUID
    var date: Date
    var duration: TimeInterval
    var notes: String
    var type: WorkoutType           // 6 types
}
```

---

## 🚀 Getting Started

### Requirements
- **iOS 17.0+**
- **Xcode 15.0+**
- **Swift 5.9+**
- Device with **Face ID** (for lock functionality)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/YearTracker.git
   cd YearTracker
   ```

2. **Open in Xcode**
   ```bash
   open YearTracker.xcodeproj
   ```

3. **Select your target device** and run

### Configuration
- Widgets will appear in the widget gallery after first app launch
- Face ID permission is requested on first authentication attempt
- All data is stored locally using UserDefaults

---

## 📝 Usage

### Year Grid
The main screen shows your year at a glance. Each dot represents one day:
- **Filled dots** = Days passed
- **Highlighted dot** = Today
- **Empty dots** = Future days

### Tracking Workouts
1. Go to the **GYM** tab
2. Tap **LOG WORKOUT** if you haven't worked out today
3. Select workout type, duration, and optional notes
4. View your weekly and monthly progress

### Setting Goals
1. Go to the **GOALS** tab
2. Tap the **+** button to add a new goal
3. Fill in title, category, priority, and milestones
4. Track progress by checking off milestones

### Year Theme
1. In the Goals tab, tap "Set Your Year Theme"
2. Enter your guiding word (e.g., "Growth", "Balance", "Focus")
3. This theme appears prominently to inspire you daily

---

## 🎨 Customization

### Colors
All colors use HSL values for easy customization. Key color tokens:
- Background: Pure black (`#000000`)
- Primary text: White with 0.9 opacity
- Secondary text: White with 0.4-0.5 opacity
- Dividers: White with 0.1 opacity
- Cards: White with 0.03-0.05 opacity

### Category Colors
Each goal category has a unique color:
- Personal: Purple
- Health: Red
- Career: Blue
- Financial: Gold
- Learning: Teal
- Relationships: Pink
- Creative: Orange

---

## 🔮 Roadmap

- [ ] iCloud sync for data backup
- [ ] Apple Watch app
- [ ] Custom start date for year tracking
- [ ] Export/share year summary
- [ ] Habit tracking integration
- [ ] Daily reflections/journaling
- [ ] Notifications for goal deadlines
- [ ] Dark/light theme toggle

---

## 👨‍💻 Author

**Sharath Chenna**

- Created: January 1, 2026
- Built with ❤️ using SwiftUI

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<div align="center">

**Make every day count.** ⏳

</div>
