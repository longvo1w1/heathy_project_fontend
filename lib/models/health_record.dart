class HealthRecord {
  final String id;
  final double weight;
  final double height;
  final double? bmi;
  final String? bmiClassification;
  final int? heartRate;
  final int? bloodSugar;
  final DateTime createdAt;

  HealthRecord({
    required this.id,
    required this.weight,
    required this.height,
    this.bmi,
    this.bmiClassification,
    this.heartRate,
    this.bloodSugar,
    required this.createdAt,
  });

  // Chuyển đổi từ JSON (API trả về) sang đối tượng Dart
  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['_id'],
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      bmi: (json['bmi'] as num?)?.toDouble(),
      bmiClassification: json['bmiClassification'],
      heartRate: (json['heartRate'] as num?)?.toInt(),
      bloodSugar: (json['bloodSugar'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}