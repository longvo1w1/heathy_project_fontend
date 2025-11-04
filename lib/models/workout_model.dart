class Workout {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String youtubeVideoId;
  final String category;

  Workout({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.youtubeVideoId,
    required this.category,
  });

  // Hàm chuyển đổi JSON (từ API) sang Model
  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['_id'],
      title: json['title'],
      description: json['description'],
      thumbnailUrl: json['thumbnailUrl'],
      youtubeVideoId: json['youtubeVideoId'],
      category: json['category'],
    );
  }
}