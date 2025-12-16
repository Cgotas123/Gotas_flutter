# 🤖 AI Assistant Guide for Gotas Project

This guide helps AI coding assistants understand the key patterns and conventions in this Flutter event tracking application.

## 📱 Project Overview

Gotas is a Flutter calendar and event tracking app with local storage and notifications. The app allows users to:
- View events on an interactive calendar
- Add/delete events with titles, descriptions, dates and times
- Receive local notifications for events
- Store events persistently on the device

## 🏗 Architecture & Code Organization

### Component Structure
```
lib/
├── screens/     # Full-screen UIs (calendar_screen.dart)
├── widgets/     # Reusable UI components
├── models/      # Data structures (Event model)
└── utils/       # Services and helpers
```

### Key Design Patterns
1. **Widget Composition**: UI is built from reusable widget components in `widgets/`
2. **Data Persistence**: Events are stored as JSON in SharedPreferences via `EventStorage`
3. **Notification System**: Local notifications scheduled via `NotificationService`
4. **Material Design 3**: Consistent theming with purple/pink color scheme

## 💾 Data Layer

### Event Model (`models/event_model.dart`)
```dart
Event(id, title, description, date, time?, reminded)
```
- All events require ID, title, description and date
- Time and reminded fields are optional
- Uses `toMap()` and `fromMap()` for JSON serialization

### Storage Pattern (`utils/event_storage.dart`)
- Events stored as JSON strings in SharedPreferences
- Key operations: `saveEvents()`, `loadEvents()`, `clearEvents()`

## 🎨 UI Conventions

1. **Color Scheme**
   - Primary: `Color(0xFF9C27B0)` (Purple)
   - Secondary: `Color(0xFFE91E63)` (Pink)
   - Use gradients for containers and cards

2. **Widget Structure**
   - Event cards have gradient backgrounds and rounded corners
   - Forms use Material input decorations
   - Consistent shadow effects and rounded corners

## 🔔 Notification System

The `NotificationService` handles local notifications:
1. Must be initialized in `main()` with `initialize()`
2. Uses timezone-aware scheduling via `timezone` package
3. Notifications channel ID: 'event_channel'

## 🛠 Development Workflows

1. **Adding New Features**
   - Place screens in `lib/screens/`
   - Reusable widgets go in `lib/widgets/`
   - Follow existing gradient/card UI patterns
   - Use `EventStorage` for persistence
   - Schedule notifications via `NotificationService`

2. **Testing**
   - Widget tests in `test/widget_test.dart`
   - Use `MaterialApp` test wrapper for widget tests

## ⚡ Common Gotchas

1. Always initialize timezone data before notifications:
   ```dart
   tz.initializeTimeZones();
   await NotificationService.initialize();
   ```

2. Event IDs must be unique for proper notification handling

3. SharedPreferences requires string serialization of event data

4. Use `setState()` after event list modifications for UI updates