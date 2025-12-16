import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_model.dart';

class EventStorage {
  static const String _eventsKey = 'events';

  // Save events to local storage
  static Future<void> saveEvents(List<Event> events) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> eventsJson = events.map((event) => json.encode(event.toMap())).toList();
    await prefs.setStringList(_eventsKey, eventsJson);
  }

  // Load events from local storage
  static Future<List<Event>> loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? eventsJson = prefs.getStringList(_eventsKey);
    
    if (eventsJson == null) return [];
    
    return eventsJson.map((eventStr) {
      final Map<String, dynamic> eventMap = json.decode(eventStr);
      return Event.fromMap(eventMap);
    }).toList();
  }

  // Clear all events
  static Future<void> clearEvents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_eventsKey);
  }
}
