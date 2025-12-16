import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_service.dart';
import 'login_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const EventTrackerApp());
}

class EventTrackerApp extends StatefulWidget {
  const EventTrackerApp({super.key});

  @override
  State<EventTrackerApp> createState() => _EventTrackerAppState();
}

class _EventTrackerAppState extends State<EventTrackerApp> {
  bool _isLoggedIn = false;
  bool _checkingStatus = true;

  @override
  void initState() {
    super.initState();
    _loadInitialAuthState();
  }

  Future<void> _loadInitialAuthState() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() {
      _isLoggedIn = loggedIn;
      _checkingStatus = false;
    });
  }

  void _handleLoginSuccess() {
    setState(() {
      _isLoggedIn = true;
    });
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D47A1),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF2196F3),
          foregroundColor: Colors.white,
        ),
      ),
      home: _checkingStatus
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : _isLoggedIn
              ? EventTrackerHomePage(onLogout: _handleLogout)
              : LoginPage(onLoginSuccess: _handleLoginSuccess),
    );
  }
}

class Event {
  final int id;
  final String title;
  final String description;
  final DateTime date;
  final bool reminded;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.reminded,
  });

  Event copyWith({bool? reminded}) {
    return Event(
      id: id,
      title: title,
      description: description,
      date: date,
      reminded: reminded ?? this.reminded,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'date': date.toIso8601String(),
        'reminded': reminded,
      };

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      date: DateTime.parse(json['date'] as String),
      reminded: json['reminded'] as bool? ?? false,
    );
  }
}

class EventTrackerHomePage extends StatefulWidget {
  final VoidCallback onLogout;

  const EventTrackerHomePage({super.key, required this.onLogout});

  @override
  State<EventTrackerHomePage> createState() => _EventTrackerHomePageState();
}

class _EventTrackerHomePageState extends State<EventTrackerHomePage> {
  final List<Event> _events = [];
  DateTime _selectedDate = DateTime.now();
  Timer? _reminderTimer;

  @override
  void initState() {
    super.initState();
    _loadEvents();

    _startReminderChecker();
    _scheduleMidnightReset();
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadEvents() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    try {
      debugPrint('Loading events for user: ${user.uid}');

      final snapshot = await FirebaseFirestore.instance
          .collection('EVENTS')
          .where('userId', isEqualTo: user.uid)
          .get();

      debugPrint('Loaded ${snapshot.docs.length} event docs from Firestore');

      final loadedEvents = snapshot.docs.map((doc) {
        final data = doc.data();
        final idFromDoc = int.tryParse(doc.id);
        final map = <String, dynamic>{
          ...data,
          'id': data['id'] ?? idFromDoc ?? DateTime.now().millisecondsSinceEpoch,
        };
        return Event.fromJson(map);
      }).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      setState(() {
        _events
          ..clear()
          ..addAll(loadedEvents);
      });
    } catch (e) {
      debugPrint('Error loading events from Firestore: $e');
    }
  }

  Future<void> _saveEvents() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    try {
      final eventsRef = FirebaseFirestore.instance.collection('EVENTS');

      debugPrint('Saving ${_events.length} events for user: ${user.uid}');

      final existing = await eventsRef
          .where('userId', isEqualTo: user.uid)
          .get();
      final batch = FirebaseFirestore.instance.batch();

      for (final doc in existing.docs) {
        batch.delete(doc.reference);
      }

      for (final event in _events) {
        final docRef = eventsRef.doc(event.id.toString());
        final data = event.toJson();
        data['userId'] = user.uid;
        batch.set(docRef, data);
      }

      await batch.commit();
      debugPrint('Finished saving events to Firestore');
    } catch (e) {
      debugPrint('Error saving events to Firestore: $e');
    }
  }

  void _startReminderChecker() {
    // Check now and every minute, similar to your React code
    _checkReminders();
    _reminderTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkReminders();
    });
  }

  void _scheduleMidnightReset() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final duration = midnight.difference(now);

    Timer(duration, () {
      setState(() {
        for (var i = 0; i < _events.length; i++) {
          _events[i] = _events[i].copyWith(reminded: false);
        }
      });
      _saveEvents();
      _scheduleMidnightReset(); // schedule next reset
    });
  }

  void _checkReminders() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var i = 0; i < _events.length; i++) {
      final e = _events[i];
      final d = DateTime(e.date.year, e.date.month, e.date.day);

      if (d == today && !e.reminded) {
        _showReminder(e);
        setState(() {
          _events[i] = e.copyWith(reminded: true);
        });
        _saveEvents();
      }
    }
  }

  void _showReminder(Event event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reminder'),
        content: Text(
          'Today: ${event.title}\n\n${event.description.isEmpty ? '' : event.description}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _addEvent(Event event) {
    setState(() {
      _events.add(event);
    });
    _saveEvents();
  }

  void _deleteEvent(Event event) {
    setState(() {
      _events.removeWhere((e) => e.id == event.id);
    });
    _saveEvents();
  }

  List<Event> _eventsForSelectedDate() {
    return _events.where((e) {
      return e.date.year == _selectedDate.year &&
          e.date.month == _selectedDate.month &&
          e.date.day == _selectedDate.day;
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> _openAddEventDialog() async {
    final result = await showDialog<Event>(
      context: context,
      builder: (context) => AddEventDialog(initialDate: _selectedDate),
    );
    if (result != null) {
      _addEvent(result);
    }
  }

  Future<void> _editEvent(Event event) async {
    final updated = await showDialog<Event>(
      context: context,
      builder: (context) => AddEventDialog(
        initialDate: event.date,
        initialEvent: event,
      ),
    );

    if (updated != null) {
      setState(() {
        final index = _events.indexWhere((e) => e.id == event.id);
        if (index != -1) {
          _events[index] = updated;
        }
      });
      _saveEvents();
    }
  }

  Future<void> _logout() async {
    await AuthService.logOut();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final eventsForDay = _eventsForSelectedDate();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _logout();
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddEventDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Date picker (acts like simple calendar)
            Card(
              elevation: 2,
              child: CalendarDatePicker(
                initialDate: _selectedDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                onDateChanged: (date) {
                  setState(() {
                    _selectedDate = date;
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            // Events list for selected day
            Expanded(
              child: Card(
                elevation: 2,
                child: eventsForDay.isEmpty
                    ? const Center(
                        child: Text('No events for this day'),
                      )
                    : ListView.builder(
                        itemCount: eventsForDay.length,
                        itemBuilder: (context, index) {
                          final e = eventsForDay[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Icon(
                                Icons.event,
                                color: Colors.blue.shade700,
                              ),
                            ),
                            title: Text(
                              e.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${e.description}\n'
                              '${TimeOfDay.fromDateTime(e.date).format(context)}',
                            ),
                            isThreeLine: true,
                            onTap: () => _editEvent(e),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blueAccent),
                                  onPressed: () => _editEvent(e),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _deleteEvent(e),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddEventDialog extends StatefulWidget {
  final DateTime initialDate;
  final Event? initialEvent;

  const AddEventDialog({
    super.key,
    required this.initialDate,
    this.initialEvent,
  });

  @override
  State<AddEventDialog> createState() => _AddEventDialogState();
}

class _AddEventDialogState extends State<AddEventDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late DateTime _selectedDateTime;

  bool get _isEditing => widget.initialEvent != null;

  @override
  void initState() {
    super.initState();
    if (widget.initialEvent != null) {
      final event = widget.initialEvent!;
      _titleController.text = event.title;
      _descriptionController.text = event.description;
      _selectedDateTime = event.date;
    } else {
      _selectedDateTime = DateTime(
        widget.initialDate.year,
        widget.initialDate.month,
        widget.initialDate.day,
        TimeOfDay.now().hour,
        TimeOfDay.now().minute,
      );
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        _selectedDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (time != null) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final description = _descriptionController.text.trim();

    Event event;
    if (_isEditing) {
      final existing = widget.initialEvent!;
      event = Event(
        id: existing.id,
        title: title,
        description: description,
        date: _selectedDateTime,
        reminded: existing.reminded,
      );
    } else {
      event = Event(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title,
        description: description,
        date: _selectedDateTime,
        reminded: false,
      );
    }

    Navigator.of(context).pop(event);
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${_selectedDateTime.year}-${_selectedDateTime.month.toString().padLeft(2, '0')}-${_selectedDateTime.day.toString().padLeft(2, '0')}';
    final timeText = TimeOfDay.fromDateTime(_selectedDateTime).format(context);

    return AlertDialog(
      title: Text(_isEditing ? 'Edit Event' : 'Add Event'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Date: $dateText')),
                TextButton(
                  onPressed: _pickDate,
                  child: const Text('Change'),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(child: Text('Time: $timeText')),
                TextButton(
                  onPressed: _pickTime,
                  child: const Text('Change'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save changes' : 'Save'),
        ),
      ],
    );
  }
}