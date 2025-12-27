class MeditationSession {
  final int? id;
  final DateTime dateTime;
  final int durationMinutes;
  final String? feedback;
  final int? rating;
  final String? audioType; // 'local', 'generated', 'youtube', 'none'
  final String? audioSource;

  MeditationSession({
    this.id,
    required this.dateTime,
    required this.durationMinutes,
    this.feedback,
    this.rating,
    this.audioType,
    this.audioSource,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dateTime': dateTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'feedback': feedback,
      'rating': rating,
      'audioType': audioType,
      'audioSource': audioSource,
    };
  }

  factory MeditationSession.fromMap(Map<String, dynamic> map) {
    return MeditationSession(
      id: map['id'] as int?,
      dateTime: DateTime.parse(map['dateTime'] as String),
      durationMinutes: map['durationMinutes'] as int,
      feedback: map['feedback'] as String?,
      rating: map['rating'] as int?,
      audioType: map['audioType'] as String?,
      audioSource: map['audioSource'] as String?,
    );
  }
}

