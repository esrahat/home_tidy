# Home Tidy - Cleaning App

A minimalist Flutter mobile application designed to help busy working moms maintain a tidy, under-control home using time-aware, energy-aware micro routines.

## 🎯 Product Philosophy

The goal is not to achieve a perfect home, but a consistently fresh and mentally manageable home. The app removes planning, decision fatigue, and guilt by recommending one realistic task that fits the user's available time and energy each day.

**Key Principles:**
- One task at a time
- Time-window based suggestions
- Energy-aware task matching
- Guilt-free usage
- Offline-first
- No AI required (version 1)

## 📱 Features

### Core Features
1. **Today Screen** - Shows the best task recommendation based on current time, energy level, and zone freshness
2. **Home Status** - Visual overview of all home zones with freshness indicators (Green/Yellow/Red)
3. **Routine** - Weekly anchor tasks for consistent maintenance
4. **Tips** - Curated cleaning tips from professional housekeeping routines
5. **Profile** - User stats, streaks, and preferences

### Quick Modes
- **2-Minute Rescue** - Quick surface wipe and tidy
- **10-Minute Refresh** - Quick clean of a small zone
- **Company Coming** - 20-minute focused clean

## 🏗️ Architecture

### Project Structure
```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── zone.dart
│   ├── task.dart
│   ├── tip.dart
│   ├── user_preferences.dart
│   └── task_completion.dart
├── services/                 # Business logic
│   ├── storage_service.dart  # Hive local storage
│   ├── task_matcher.dart     # Task recommendation algorithm
│   └── seed_data.dart        # Initial data
├── providers/                # State management
│   └── app_provider.dart     # Main app state (Provider pattern)
├── screens/                  # UI screens
│   ├── splash_screen.dart
│   ├── onboarding_screen.dart
│   ├── today_screen.dart
│   ├── home_status_screen.dart
│   ├── routine_screen.dart
│   ├── tips_screen.dart
│   ├── profile_screen.dart
│   └── main_navigation.dart
├── widgets/                  # Reusable UI components
│   ├── task_card.dart
│   ├── zone_status_card.dart
│   ├── quick_mode_card.dart
│   ├── energy_badge.dart
│   └── status_indicator.dart
├── theme/                    # Design system
│   └── app_theme.dart        # Colors, typography, spacing
└── utils/                    # Utilities
    └── time_window.dart      # Time window detection
```

### Design Principles

1. **Minimalist UI/UX**
   - Clean, uncluttered interface
   - Soft, calming color palette
   - Clear typography hierarchy
   - Generous white space

2. **Responsive Design**
   - Phone: Bottom navigation bar
   - iPad: Side navigation rail
   - Adaptive layouts for different screen sizes

3. **Clean Code Architecture**
   - Separation of concerns (Models, Services, UI)
   - Provider pattern for state management
   - Reusable widgets
   - Clear naming conventions

## 🛠️ Technology Stack

- **Flutter** - Cross-platform mobile framework
- **Provider** - State management
- **Hive** - Local NoSQL database (offline-first)
- **Material Design 3** - Modern UI components

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  intl: ^0.19.0
  shared_preferences: ^2.2.2
  cupertino_icons: ^1.0.2
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.6)
- Dart SDK
- iOS Simulator / Android Emulator or physical device

### Installation

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

### First Launch Flow

1. **Splash Screen** - Initializes data and checks onboarding status
2. **Onboarding** (if first launch):
   - Step 1: Welcome
   - Step 2: Select time windows (morning, midday, after work, evening, before sleep)
   - Step 3: Set energy levels for each window
   - Step 4: Select priority zones (optional)
   - Step 5: Household setup (kids, pets, baseline mess, notifications)
3. **Main App** - Navigation with 5 tabs

## 🧠 Task Matching Algorithm

The app uses a simple, rule-based algorithm (no AI) to recommend tasks:

1. **Detect** current or next available time window
2. **Read** user energy level for that window
3. **Filter** tasks by:
   - Time window availability
   - Energy level match
   - Time preference (min-max minutes)
   - Cooldown period (tasks can't be suggested too frequently)
4. **Score** tasks based on:
   - Priority zone bonus (+30)
   - Urgency (lower freshness = higher score)
   - Impact score (how much freshness improves)
   - Zone priority (1-3, where 1 is highest)
5. **Select** top-scoring task
6. **Allow** swapping to alternative tasks

## 📊 Data Models

### Zone
- Represents a home area (Kitchen, Living Room, etc.)
- Tracks freshness score (0-100)
- Calculates decay over time
- Status: Green (70+), Yellow (40-69), Red (<40)

### Task
- Cleaning task with steps
- Time estimate, energy requirement
- Impact score (how much it improves freshness)
- Cooldown period

### User Preferences
- Selected time windows
- Energy levels per window
- Preferred time range
- Priority zones
- Household info

## 🎨 Design System

### Colors
- **Primary**: Soft Blue (#6B9BD2)
- **Secondary**: Mint (#9BC4CB)
- **Accent**: Warm Peach (#F4A261)
- **Success**: Green (#52B788)
- **Warning**: Orange (#FFB74D)
- **Error**: Light Red (#E57373)

### Typography
- Uses system font (SF Pro Display on iOS)
- Clear hierarchy: Display → Headline → Title → Body → Label
- Generous line height for readability

### Spacing
- Consistent spacing scale (4, 8, 16, 24, 32, 48)
- Card padding: 16-24px
- Section spacing: 24-32px

## 📱 Screen Descriptions

### Today Screen
- Shows "Best Task Now" card with:
  - Task title and zone
  - Estimated time and energy level
  - Explanation of why it was chosen
  - Actions: Done, Swap, Start Timer, Snooze
- Quick Modes section for emergency cleaning

### Home Status Screen
- Overview of all zones with freshness indicators
- Summary statistics (Fresh/Needs Attention/Urgent counts)
- Sorted by urgency (lowest freshness first)

### Routine Screen
- Weekly anchor tasks (one per day)
- Auto-generate routine option
- No-clean days setting

### Tips Screen
- Curated tips from professional routines
- Filterable by zone, duration, energy
- Expandable cards with bullet points

### Profile Screen
- User statistics (total tasks, this week, streak)
- Preferences management
- Recent activity history

## 🔄 State Management

Uses **Provider** pattern:
- `AppProvider` - Main app state
- Manages: zones, tasks, tips, preferences, completions
- Notifies listeners on state changes
- Persists to Hive storage

## 💾 Data Storage

- **Hive** - Local NoSQL database
- All data stored locally (offline-first)
- No backend required for version 1
- Seed data loaded on first launch

## 🧪 Testing Considerations

The app is structured for easy testing:
- Services are pure functions (TaskMatcher)
- Models are simple data classes
- Provider pattern allows easy mocking
- Widgets are reusable and testable

## 🚢 Future Enhancements (Not in v1)

- Timer functionality
- Push notifications
- Task history analytics
- Custom task creation
- Photo before/after
- Social sharing
- AI-powered suggestions (future version)

## 📝 Code Quality

- Follows Flutter best practices
- Clean, readable code
- Consistent naming conventions
- Separation of concerns
- Reusable components
- Error handling
- Type safety

## 🎓 Learning Points

This project demonstrates:
1. **Flutter fundamentals** - Widgets, state management, navigation
2. **Clean architecture** - Models, services, UI separation
3. **State management** - Provider pattern
4. **Local storage** - Hive database
5. **Responsive design** - Phone and iPad layouts
6. **UI/UX design** - Minimalist, modern interface
7. **Algorithm design** - Task matching logic

## 📄 License

This is a learning project.

---

**Built with ❤️ for busy working moms who deserve a manageable home**
