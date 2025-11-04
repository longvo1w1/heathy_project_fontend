class Reminder {
  final String id;
  final String type;
  final String time;
  final String cycle;
  final bool isActive;

  Reminder({
    required this.id,
    required this.type,
    required this.time,
    required this.cycle,
    required this.isActive,
  });

  // Chuyển đổi từ JSON sang đối tượng Dart
  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['_id'],
      type: json['type'],
      time: json['time'],
      cycle: json['cycle'],
      isActive: json['isActive'] ?? false,
    );
  }
}