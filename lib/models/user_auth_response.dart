class Settings {
  final String language;
  final String unit;
  final bool notificationsEnabled;

  Settings({
    required this.language,
    required this.unit,
    required this.notificationsEnabled,
  });

  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      language: json['language'] ?? 'vi',
      unit: json['unit'] ?? 'metric',
      notificationsEnabled: json['notificationsEnabled'] ?? true,
    );
  }
}

class UserAuthResponse {
  final String id;
  final String name;
  final String email;
  final String token;
  final Settings settings;

  UserAuthResponse({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
    required this.settings,
  });

  factory UserAuthResponse.fromJson(Map<String, dynamic> json) {
    return UserAuthResponse(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      token: json['token'],
      settings: Settings.fromJson(json['settings']),
    );
  }
}