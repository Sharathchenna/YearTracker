# YearTracker Agent Guidelines

This document provides guidelines for AI coding agents working on the YearTracker iOS app.

## Project Overview

YearTracker is a SwiftUI iOS app that visualizes year progress with a luxury minimalist aesthetic. It includes:
- Main app with 5 tabs: Year Grid, Stats, Gym, Goals, Settings
- Widget extension with 16+ widgets (home screen and lock screen)
- Face ID authentication for app lock

## Build Commands

### Build the main app
```bash
xcodebuild -project YearTracker.xcodeproj -scheme YearTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 16' build
```

### Build widgets extension
```bash
xcodebuild -project YearTracker.xcodeproj -scheme YearTrackerWidgetsExtension -sdk iphonesimulator build
```

### Clean build
```bash
xcodebuild -project YearTracker.xcodeproj -scheme YearTracker clean
```

### Open in Xcode (preferred for development)
```bash
open YearTracker.xcodeproj
```

## Testing

This project does not currently have unit tests. To add tests:
1. Create a test target in Xcode
2. Use XCTest framework for unit tests
3. Run tests: `xcodebuild test -project YearTracker.xcodeproj -scheme YearTracker -destination 'platform=iOS Simulator,name=iPhone 16'`

## Project Structure

```
YearTracker/
├── YearTrackerApp.swift       # App entry point with @main, handles Face ID
├── ContentView.swift          # Root view, Color(hex:) extension
├── Models/
│   ├── Goal.swift             # Goal, Milestone, GoalCategory, GoalPriority
│   ├── GoalStore.swift        # Goal persistence (ObservableObject)
│   ├── Workout.swift          # Workout, WorkoutType
│   └── WorkoutStore.swift     # Workout persistence (ObservableObject)
├── Views/
│   ├── MainTabView.swift      # Tab bar with 5 tabs
│   ├── LockScreenView.swift   # Face ID lock screen
│   ├── Screens/               # Main screen views
│   └── Sheets/                # Modal sheet views
└── Utilities/
    └── BiometricAuthManager.swift  # Face ID authentication

YearTrackerWidgets/
├── YearTrackerWidgets.swift       # All widget implementations (1800+ lines)
├── YearTrackerWidgetsBundle.swift # Widget bundle registration
└── YearTrackerWidgetsControl.swift # Control widget (placeholder)
```

## Code Style Guidelines

### Imports
- Order: Foundation, SwiftUI, then other frameworks (WidgetKit, LocalAuthentication, Combine)
- One import per line
- No unused imports

```swift
import Foundation
import SwiftUI
import Combine
```

### File Headers
Every Swift file should include a header comment:
```swift
//
//  FileName.swift
//  YearTracker
//
//  Created by Sharath Chenna on DD/MM/YY.
//
```

### Naming Conventions
- **Types**: PascalCase (`GoalStore`, `WorkoutType`, `YearGridView`)
- **Properties/Variables**: camelCase (`dayOfYear`, `yearProgress`, `isUnlocked`)
- **Constants**: camelCase (`goalsKey`, `themeKey`)
- **Enums**: PascalCase type, camelCase cases (`GoalCategory.personal`)
- **Views**: Suffix with `View` (`StatsView`, `GoalDetailView`)
- **Sheets**: Suffix with `Sheet` (`LogWorkoutSheet`)
- **Stores**: Suffix with `Store` (`GoalStore`, `WorkoutStore`)

### Type Annotations
- Explicit types for complex expressions, inferred for simple ones
- Use `private` for implementation details
- Use computed properties for derived values

```swift
private let calendar = Calendar.current

private var dayOfYear: Int {
    calendar.ordinality(of: .day, in: .year, for: currentDate) ?? 1
}
```

### SwiftUI Views
- Use `private var` for subviews to organize complex views
- Use MARK comments to separate logical sections
- Extract reusable components as separate structs

```swift
struct MyView: View {
    var body: some View {
        VStack {
            headerSection
            contentSection
        }
    }
    
    // MARK: - Header
    private var headerSection: some View { ... }
    
    // MARK: - Content
    private var contentSection: some View { ... }
}
```

### Color Scheme (Luxury Minimalist)
- Background: Pure black (`Color.black`)
- Primary text: `Color.white.opacity(0.9)`
- Secondary text: `Color.white.opacity(0.4)` to `0.5`
- Muted elements: `Color.white.opacity(0.35)`
- Dividers/borders: `Color.white.opacity(0.1)`
- Cards: `Color.white.opacity(0.03)` to `0.05`

### Typography
- Headers: `.system(size: 11, weight: .semibold, design: .monospaced)` with `.tracking(6)`
- Body monospaced: `.system(size: 14, weight: .medium, design: .monospaced)`
- Large numbers: `.system(size: 36, weight: .light, design: .monospaced)`
- Labels: `.system(size: 9-10, weight: .medium, design: .monospaced)` with `.tracking(1-2)`

### State Management
- Use `@StateObject` for owned ObservableObjects in views
- Use `@ObservedObject` for passed-in ObservableObjects
- Use `@State` for view-local state
- Use `@Published` in ObservableObject classes

```swift
class GoalStore: ObservableObject {
    @Published var goals: [Goal] = []
    
    func addGoal(_ goal: Goal) { ... }
}

struct GoalsView: View {
    @StateObject private var store = GoalStore()
}
```

### Data Persistence
- Use UserDefaults with `try? JSONEncoder/JSONDecoder`
- Define keys as private constants
- Load in `init()`, save after mutations

```swift
private let goalsKey = "yeartracker_goals"

private func loadGoals() {
    if let data = UserDefaults.standard.data(forKey: goalsKey),
       let decoded = try? JSONDecoder().decode([Goal].self, from: data) {
        goals = decoded
    }
}

private func saveGoals() {
    if let encoded = try? JSONEncoder().encode(goals) {
        UserDefaults.standard.set(encoded, forKey: goalsKey)
    }
}
```

### Error Handling
- Use optional binding with guard/if-let
- Provide default values with `?? defaultValue`
- For Face ID errors, map `LAError` codes to user-friendly messages

### Animations
- Use `.animation(.easeInOut(duration: 0.3), value:)` modifier
- Use `withAnimation { }` for state changes
- Prefer `.easeInOut` for UI transitions

### Widget Development
- Widgets are in `YearTrackerWidgets/`
- Use `TimelineProvider` for data
- Support multiple widget families in one Widget struct when views share logic
- Use `containerBackground(.fill.tertiary, for: .widget)` for iOS 17+

## Common Patterns

### View Hierarchy for Screens
```swift
struct ScreenView: View {
    @StateObject private var store = SomeStore()
    @State private var showingSheet = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    headerSection
                    // content sections
                    Spacer().frame(height: 120) // bottom padding for tab bar
                }
                .padding(.horizontal, 20)
            }
        }
        .sheet(isPresented: $showingSheet) { ... }
    }
}
```

### Card Components
```swift
.padding(20)
.background(
    RoundedRectangle(cornerRadius: 16)
        .fill(Color.white.opacity(0.03))
)
```

### Button Styling
```swift
.foregroundColor(.black)
.padding(.horizontal, 24)
.padding(.vertical, 12)
.background(Capsule().fill(Color.white.opacity(0.95)))
```

## Requirements
- iOS 17.0+
- Swift 5.9+
- Xcode 15.0+
- Device with Face ID for lock functionality
