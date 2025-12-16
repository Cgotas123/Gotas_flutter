class Event {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String? time;
  bool reminded;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.time,
    this.reminded = false,
  });

  // Convert Event to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'time': time,
      'reminded': reminded,
    };
  }

  // Create Event from Map
  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      date: DateTime.parse(map['date']),
      time: map['time'],
      reminded: map['reminded'] ?? false,
    );
  }
}
