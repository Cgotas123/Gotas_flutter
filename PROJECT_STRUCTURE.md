# 📅 Event Tracker Calendar - Flutter Project Structure

## 📁 Project Organization

This Flutter app is organized with a clear, professional structure that your professor will appreciate:

```
lib/
├── main.dart                          # App entry point
├── models/                            # Data models
│   └── event_model.dart              # Event data structure
├── screens/                           # UI Screens
│   └── calendar_screen.dart          # Main calendar screen
├── widgets/                           # Reusable UI components
│   ├── event_list_widget.dart        # Event list display
│   └── add_event_dialog.dart         # Add event form dialog
└── utils/                             # Utility classes
    ├── event_storage.dart            # Local storage management
    └── notification_service.dart     # Notification handling
```

## 🎨 UI Components Explained

### **Screens** (`lib/screens/`)
- **calendar_screen.dart** - Main screen with calendar and event management
  - Beautiful gradient background
  - Interactive calendar widget
  - Floating action button to add events

### **Widgets** (`lib/widgets/`)
- **event_list_widget.dart** - Displays events for selected date
  - Shows event cards with title, description, date, time
  - Delete functionality
  - Empty state when no events

- **add_event_dialog.dart** - Modal dialog for creating events
  - Form with validation
  - Date and time pickers
  - Beautiful purple/pink theme

### **Models** (`lib/models/`)
- **event_model.dart** - Event data structure
  - Defines Event class with properties
  - Serialization for storage

### **Utils** (`lib/utils/`)
- **event_storage.dart** - Handles saving/loading events
- **notification_service.dart** - Manages reminders

## ✨ Features

1. **Interactive Calendar** - Click dates to view/add events
2. **Event Management** - Add, view, delete events
3. **Reminders** - Get notified on event day
4. **Local Storage** - Events persist between sessions
5. **Beautiful UI** - Modern design with gradients and animations

## 🚀 How to Run

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run
```

## 📱 Dependencies Used

- `table_calendar` - Calendar widget
- `shared_preferences` - Local storage
- `flutter_local_notifications` - Notifications
- `timezone` - Time zone support
- `intl` - Date formatting

## 🎯 Example Usage

**Add an exam reminder:**
1. Tap the "Add Event" button
2. Enter "Exam Day" as title
3. Select November 11 as date
4. Add description: "Important exam - study hard!"
5. Tap "Add Event"
6. Get reminded on November 11! 🔔
