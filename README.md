# Workout Automation App - Native iOS Development Workflow

## Tech Stack (Native iOS)

**Frontend:** SwiftUI (modern, declarative UI)
**Backend:** Firebase (Authentication + Firestore + Cloud Functions)
**Local Storage:** Core Data (offline-first) + CloudKit (iCloud sync)
**AI Integration:** Anthropic Claude API via URLSession
**Additional iOS Features:**
- HealthKit (sync with Apple Health)
- WidgetKit (home screen widgets)
- WatchOS companion app (Phase 3)

## Project Structure
```
WorkoutApp/
├── App/
│   ├── WorkoutAppApp.swift
│   └── AppDelegate.swift
├── Models/
│   ├── User.swift
│   ├── Exercise.swift
│   ├── Program.swift
│   ├── WorkoutTemplate.swift
│   ├── WorkoutLog.swift
│   └── ProgressMetrics.swift
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── ProgramViewModel.swift
│   ├── WorkoutViewModel.swift
│   └── ProgressViewModel.swift
├── Views/
│   ├── Authentication/
│   ├── ProgramCreation/
│   ├── WorkoutLogging/
│   ├── Progress/
│   └── Settings/
├── Services/
│   ├── FirebaseService.swift
│   ├── ClaudeAPIService.swift
│   ├── CoreDataManager.swift
│   ├── HealthKitManager.swift
│   └── ProgressionEngine.swift
├── Utilities/
│   ├── Extensions/
│   └── Constants.swift
└── Resources/
    ├── Assets.xcassets
    └── Exercises.json
```

## Core Data Models (Swift)

```swift
// User Model
struct User: Codable, Identifiable {
    let id: String
    var name: String
    var email: String
    var preferences: UserPreferences
    var createdAt: Date
}

struct UserPreferences: Codable {
    var goal: WorkoutGoal
    var experienceLevel: ExperienceLevel
    var trainingDays: Int
    var availableEquipment: [Equipment]
}

enum WorkoutGoal: String, Codable {
    case muscleBuilding = "muscle_building"
    case weightLoss = "weight_loss"
    case strength = "strength"
}

// Exercise Model
struct Exercise: Codable, Identifiable {
    let id: String
    var name: String
    var muscleGroups: [MuscleGroup]
    var equipment: Equipment
    var difficulty: Difficulty
    var category: ExerciseCategory
    var instructions: String
    var videoURL: URL?
}

// Program Model
struct Program: Codable, Identifiable {
    let id: String
    var userId: String
    var name: String
    var startDate: Date
    var endDate: Date
    var goal: WorkoutGoal
    var status: ProgramStatus
    var numberOfWeeks: Int
    var workoutTemplates: [WorkoutTemplate]
}

// WorkoutTemplate (scheduled workout)
struct WorkoutTemplate: Codable, Identifiable {
    let id: String
    var programId: String
    var weekNumber: Int
    var dayNumber: Int
    var name: String
    var exercises: [ExerciseTemplate]
}

struct ExerciseTemplate: Codable, Identifiable {
    let id: String
    var exerciseId: String
    var targetSets: Int
    var targetReps: Int
    var targetWeight: Double?
    var restTime: Int // seconds
}

// WorkoutLog (completed workout)
struct WorkoutLog: Codable, Identifiable {
    let id: String
    var userId: String
    var templateId: String
    var date: Date
    var duration: TimeInterval
    var exercises: [ExerciseLog]
    var completed: Bool
}

struct ExerciseLog: Codable, Identifiable {
    let id: String
    var exerciseId: String
    var sets: [SetLog]
}

struct SetLog: Codable, Identifiable {
    let id: String
    var setNumber: Int
    var reps: Int
    var weight: Double
    var rpe: Int? // Rate of Perceived Exertion
    var completed: Bool
}
```

## Phase 1: MVP Features (Priority Order)

**Must Have (Weeks 2-4):**
1. ✅ Firebase Authentication (Sign in with Apple)
2. ✅ Exercise library with CRUD
3. ✅ Program generator (goal-based)
4. ✅ Workout logger with timer
5. ✅ Basic progressive overload

**Should Have (Weeks 5-7):**
6. ✅ Claude API integration
7. ✅ Progress charts (Swift Charts)
8. ✅ Core Data offline caching
9. ✅ Export workout history

**Nice to Have (Weeks 8-10):**
10. HealthKit integration
11. Home screen widgets
12. Rest day tracking
13. Apple Watch companion

## Progressive Overload Engine

```swift
class ProgressionEngine {
    
    // Rule-based progression
    func calculateNextWeekTargets(
        exercise: Exercise,
        recentLogs: [ExerciseLog],
        currentTemplate: ExerciseTemplate
    ) -> ExerciseTemplate {
        
        var newTemplate = currentTemplate
        let performanceScore = calculatePerformanceScore(logs: recentLogs)
        
        switch performanceScore {
        case .exceededTargets:
            // Increase weight by 2.5-5 lbs
            newTemplate.targetWeight? += getWeightIncrement(for: exercise)
        case .metTargets:
            // Small increase or maintain
            newTemplate.targetWeight? += getWeightIncrement(for: exercise) * 0.5
        case .missedTargets:
            // Keep same weight
            break
        case .significantlyMissed:
            // Reduce weight by 10%
            newTemplate.targetWeight? *= 0.9
        }
        
        return newTemplate
    }
    
    // AI-powered adaptation
    func getAIRecommendations(
        program: Program,
        weeklyLogs: [WorkoutLog],
        completion: @escaping (ProgramAdjustments) -> Void
    ) {
        let service = ClaudeAPIService()
        let prompt = buildPrompt(program: program, logs: weeklyLogs)
        
        service.getWorkoutRecommendations(prompt: prompt) { result in
            switch result {
            case .success(let adjustments):
                completion(adjustments)
            case .failure(let error):
                print("AI error: \(error)")
                // Fall back to rule-based
            }
        }
    }
}
```

## Phase 2: Implementation Roadmap

### Week 1: Setup & Planning
- [ ] Install Xcode (latest version)
- [ ] Create new iOS project (SwiftUI App)
- [ ] Set up Git repository
- [ ] Configure Firebase project
- [ ] Add GoogleService-Info.plist
- [ ] Install Firebase SDK via SPM
- [ ] Design app flow (sketch wireframes)
- [ ] Set up Core Data model

### Week 2: Authentication & User Setup
**Files to Create:**
- `AuthViewModel.swift`
- `LoginView.swift`
- `SignUpView.swift`
- `OnboardingView.swift`

**Tasks:**
- [ ] Implement Firebase Authentication
- [ ] Add Sign in with Apple
- [ ] Create user profile setup
- [ ] Collect preferences (goals, experience, equipment)
- [ ] Save user to Firestore

### Week 3: Exercise Library
**Files to Create:**
- `Exercise.swift`
- `ExerciseListView.swift`
- `ExerciseDetailView.swift`
- `ExerciseFormView.swift`
- `FirebaseService.swift`

**Tasks:**
- [ ] Create exercise data model
- [ ] Build list with search/filter
- [ ] Implement CRUD operations
- [ ] Add categories and tags
- [ ] Import existing exercises from Google Sheets
- [ ] Add exercise images/videos

### Week 4-5: Program Generator
**Files to Create:**
- `ProgramViewModel.swift`
- `ProgramCreationView.swift`
- `ProgramGeneratorEngine.swift`
- `WorkoutSplitGenerator.swift`

**Tasks:**
- [ ] Build program creation UI
  - Goal selection
  - Duration picker (6-8 weeks)
  - Training frequency
- [ ] Implement workout split logic
  - Push/Pull/Legs
  - Upper/Lower
  - Full Body
- [ ] Create exercise selection algorithm
- [ ] Generate workout templates
- [ ] Calculate starting weights
- [ ] Save program to Firestore

### Week 6-7: Workout Logger (CORE FEATURE!)
**Files to Create:**
- `WorkoutViewModel.swift`
- `ActiveWorkoutView.swift`
- `ExerciseLogView.swift`
- `SetInputView.swift`
- `RestTimerView.swift`

**Tasks:**
- [ ] Build workout session UI
- [ ] Display today's workout template
- [ ] Create set/rep/weight input
- [ ] Implement rest timer with notifications
- [ ] Add notes for each exercise
- [ ] Calculate total volume
- [ ] Save workout log to Firestore
- [ ] Update Core Data for offline

**Code Sample:**
```swift
class WorkoutViewModel: ObservableObject {
    @Published var currentWorkout: WorkoutLog?
    @Published var isRestTimerActive = false
    @Published var restTimeRemaining: Int = 0
    
    func startWorkout(template: WorkoutTemplate) {
        currentWorkout = WorkoutLog(
            id: UUID().uuidString,
            userId: currentUserId,
            templateId: template.id,
            date: Date(),
            duration: 0,
            exercises: template.exercises.map { ExerciseLog(from: $0) },
            completed: false
        )
    }
    
    func logSet(exerciseIndex: Int, set: SetLog) {
        currentWorkout?.exercises[exerciseIndex].sets.append(set)
        startRestTimer(duration: getRestTime(for: exerciseIndex))
    }
    
    func completeWorkout() async {
        guard var workout = currentWorkout else { return }
        workout.completed = true
        workout.duration = Date().timeIntervalSince(workout.date)
        
        try? await FirebaseService().saveWorkoutLog(workout)
        await calculateNextWeekProgression()
    }
}
```

### Week 8-9: Progressive Overload & AI
**Files to Create:**
- `ProgressionEngine.swift`
- `ClaudeAPIService.swift`
- `ProgressionSettingsView.swift`

**Tasks:**
- [ ] Implement rule-based progression
- [ ] Create Claude API service wrapper
- [ ] Build prompt for workout adaptation
- [ ] Parse Claude's JSON responses
- [ ] Weekly auto-adjustment system
- [ ] User review/override interface

**Claude API Integration:**
```swift
class ClaudeAPIService {
    let apiKey = "YOUR_API_KEY" // Store in Keychain!
    let endpoint = "https://api.anthropic.com/v1/messages"
    
    func getWorkoutRecommendations(prompt: String) async throws -> ProgramAdjustments {
        var request = URLRequest(url: URL(string: endpoint)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        
        let body: [String: Any] = [
            "model": "claude-sonnet-4-20250514",
            "max_tokens": 1024,
            "messages": [[
                "role": "user",
                "content": prompt
            ]]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        
        return try parseAdjustments(from: response.content.first?.text ?? "")
    }
}
```

### Week 10-11: Progress Analytics
**Files to Create:**
- `ProgressViewModel.swift`
- `ProgressDashboardView.swift`
- `ChartViews.swift`
- `ReportGenerator.swift`

**Tasks:**
- [ ] Create progress dashboard
- [ ] Build charts using Swift Charts:
  - Weight progression per exercise
  - Total volume over time
  - Workout frequency
  - Body weight tracking
- [ ] Generate end-of-program report
- [ ] Compare programs
- [ ] Export to PDF
- [ ] Share functionality

**Charts Example:**
```swift
import Charts

struct ProgressDashboardView: View {
    @StateObject var viewModel: ProgressViewModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Weight progression
                Chart(viewModel.strengthProgress) { data in
                    LineMark(
                        x: .value("Date", data.date),
                        y: .value("Weight", data.weight)
                    )
                    .foregroundStyle(by: .value("Exercise", data.exerciseName))
                }
                .frame(height: 300)
                
                // Volume chart
                Chart(viewModel.volumeData) { data in
                    BarMark(
                        x: .value("Week", data.week),
                        y: .value("Volume", data.totalVolume)
                    )
                }
                .frame(height: 250)
            }
        }
        .navigationTitle("Progress")
    }
}
```

### Week 12: Core Data & Offline
**Files to Create:**
- `WorkoutApp.xcdatamodeld`
- `CoreDataManager.swift`
- `SyncManager.swift`

**Tasks:**
- [ ] Create Core Data entities
- [ ] Implement bidirectional sync
- [ ] Handle offline logging
- [ ] Sync when online
- [ ] Conflict resolution

### Week 13-14: Polish & Advanced Features
**Tasks:**
- [ ] Add haptic feedback
- [ ] Implement HealthKit
  - Request permissions
  - Write workout data
  - Read heart rate
- [ ] Create home screen widgets
- [ ] Add Siri shortcuts
- [ ] Improve animations
- [ ] Error handling
- [ ] User testing

### Week 15: TestFlight & Launch
**Tasks:**
- [ ] Create App Store listing
- [ ] Take screenshots
- [ ] Write description
- [ ] Set up TestFlight
- [ ] Beta test
- [ ] Fix bugs
- [ ] Submit to App Store

## Key Workflows

### Workflow 1: Create New Program
```
1. User selects goal (muscle gain, fat loss, strength)
2. User selects duration (6-8 weeks)
3. User selects training frequency (3-6 days/week)
4. User selects available equipment
5. System filters exercises
6. System generates workout split
7. System assigns exercises to days
8. System calculates starting weights
9. Save to database
10. Display schedule
```

### Workflow 2: Log Workout
```
1. User opens today's workout
2. App shows exercises with targets
3. For each exercise:
   - Complete set
   - Input reps & weight
   - Rest timer starts
   - Repeat
4. Mark complete
5. Save to Firestore + Core Data
6. Analyze performance
```

### Workflow 3: Weekly AI Adaptation
```
1. End of week: compile performance
2. Send to Claude API:
   - Last 2 weeks of logs
   - Current program
   - User goals
3. Claude suggests:
   - Weight adjustments
   - Volume modifications
   - Exercise substitutions
   - Deload timing
4. Apply to next week
5. User reviews/overrides
```

### Workflow 4: Progress Reports
```
1. Complete program
2. Query all workout logs
3. Calculate metrics:
   - Total volume
   - Strength gains
   - Consistency
   - Volume progression
4. Generate visualizations
5. Display summary
6. Export/share
```

## Data Migration from Google Sheets

```swift
class GoogleSheetsImporter {
    func importFromSheets(csvURL: URL) async throws {
        let data = try String(contentsOf: csvURL)
        let rows = data.components(separatedBy: "\n")
        
        let exercises = rows.compactMap { parseExercise(from: $0) }
        
        for exercise in exercises {
            try await FirebaseService().addExercise(exercise)
        }
    }
}
```

## Essential Xcode Setup

**Swift Package Dependencies:**
```
Firebase iOS SDK:
https://github.com/firebase/firebase-ios-sdk

(Charts built-in iOS 16+)
```

**Info.plist Permissions:**
```xml
<key>NSHealthShareUsageDescription</key>
<string>Track your workouts in Apple Health</string>

<key>NSHealthUpdateUsageDescription</key>
<string>Save workout data to Apple Health</string>

<key>NSCameraUsageDescription</key>
<string>Take progress photos</string>
```

## Development Tips for iOS

1. **Use SwiftUI** - Modern, declarative, less code
2. **Combine Framework** - Reactive programming
3. **Async/Await** - All network calls
4. **Preview Canvas** - Test UI without running
5. **Instruments** - Profile performance
6. **MVVM Architecture** - Keep views simple
7. **Unit Tests** - Test ProgressionEngine
8. **SF Symbols** - Free icon library
9. **HIG** - Follow Human Interface Guidelines

## Portfolio Highlights

**Showcase these skills:**
- ✅ SwiftUI + Combine
- ✅ MVVM architecture
- ✅ Firebase integration
- ✅ Core Data + CloudKit
- ✅ REST API integration (Claude)
- ✅ HealthKit
- ✅ Swift Charts
- ✅ Async/Await
- ✅ Unit testing
- ✅ Clean code structure

## Next Steps

1. **Create Xcode project** (SwiftUI App)
2. **Set up Firebase** project
3. **Sketch first 3 screens**
4. **Start with Week 2** (Authentication)
5. **Build exercise list** (Week 3)

This will be an impressive portfolio piece showing real-world iOS development skills!
