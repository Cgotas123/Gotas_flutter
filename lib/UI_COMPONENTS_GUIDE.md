# 🎨 UI Components Guide - For Professor Review

## Flutter/Dart UI Structure

This document explains the **Dart UI components** in the `lib` folder.

---

## 📱 Main Screen (User Interface)

### **1. Calendar Screen** (`lib/screens/calendar_screen.dart`)
**Purpose:** Main UI screen of the app

**UI Elements:**
- ✨ Gradient background (purple to blue)
- 📅 Interactive calendar widget
- 📋 Event list panel
- ➕ Floating "Add Event" button

**Key UI Code:**
```dart
// Beautiful gradient background
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [purple, blue, pink]
    )
  )
)

// Calendar widget
TableCalendar(
  selectedDayPredicate: ...
  onDaySelected: ...
  calendarStyle: ...
)
```

---

## 🎯 Widget Components (Reusable UI)

### **2. Event List Widget** (`lib/widgets/event_list_widget.dart`)
**Purpose:** Displays events for selected date

**UI Features:**
- Event cards with gradient backgrounds
- Title, description, date, time display
- Delete button for each event
- Empty state illustration when no events

**Visual Design:**
- Card-based layout
- Purple/pink gradient containers
- Shadow effects
- Rounded corners

### **3. Add Event Dialog** (`lib/widgets/add_event_dialog.dart`)
**Purpose:** Form dialog to add new events

**UI Elements:**
- Text input fields (Title, Description)
- Date picker button
- Time picker button
- Submit and Cancel buttons
- Form validation indicators

**Interactive Features:**
- Date picker opens calendar
- Time picker opens clock
- Real-time validation
- Purple theme styling

---

## 📦 Data Models

### **4. Event Model** (`lib/models/event_model.dart`)
**Purpose:** Data structure for events

```dart
class Event {
  String id;
  String title;
  String description;
  DateTime date;
  String? time;
  bool reminded;
}
```

---

## 🛠️ Utility Functions

### **5. Event Storage** (`lib/utils/event_storage.dart`)
**Purpose:** Save/load events using SharedPreferences
- Persists data locally
- JSON serialization

### **6. Notification Service** (`lib/utils/notification_service.dart`)
**Purpose:** Manages reminder notifications
- Schedules notifications
- Shows alerts on event day

---

## 🎨 UI Design Highlights

### **Color Scheme:**
- Primary: Purple (#9C27B0)
- Secondary: Pink (#E91E63)
- Gradients: Purple → Pink

### **UI Patterns:**
- Material Design 3
- Card-based layouts
- Gradient backgrounds
- Smooth animations
- Shadow effects

### **User Flow:**
1. User sees calendar screen
2. Taps date → shows events
3. Taps "Add Event" → opens dialog
4. Fills form → submits
5. Event appears on calendar
6. Gets reminder notification

---

## 📂 File Organization Summary

```
lib/
├── main.dart                    ← App entry point
├── screens/                     ← Full-screen UIs
│   └── calendar_screen.dart    ← Main calendar UI
├── widgets/                     ← Reusable UI components
│   ├── event_list_widget.dart  ← Event display UI
│   └── add_event_dialog.dart   ← Add event form UI
├── models/                      ← Data structures
│   └── event_model.dart        ← Event data model
└── utils/                       ← Helper functions
    ├── event_storage.dart      ← Storage utility
    └── notification_service.dart ← Notification utility
```

**This structure follows industry best practices:**
- ✅ Separation of concerns
- ✅ Reusable components
- ✅ Clean architecture
- ✅ Easy to maintain and test

---

## 🎓 For Professor's Review

**Where are the Dart UI components?**
→ All UI components are in:
  - `lib/screens/` - Main screens
  - `lib/widgets/` - Reusable UI widgets

**What UI framework is used?**
→ Flutter with Material Design 3

**Key UI Files:**
1. `calendar_screen.dart` - Main screen (350+ lines of UI code)
2. `event_list_widget.dart` - Event display widget (130+ lines)
3. `add_event_dialog.dart` - Add event form (200+ lines)

**Total:** 680+ lines of Dart UI code! 🎉
