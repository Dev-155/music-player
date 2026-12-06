class Track {
  const Track({
    required this.id,
    required this.title,
    required this.fileName,
    required this.uploadedAt,
    required this.isPublic,
    this.genre,
    this.ownerId,
    this.artistUsername,
  });

  final int id;
  final String title;
  final String fileName;
  final DateTime uploadedAt;
  final bool isPublic;
  final String? genre;
  final int? ownerId;
  final String? artistUsername;

  String get formattedDate {
    final day = uploadedAt.day.toString().padLeft(2, '0');
    final month = uploadedAt.month.toString().padLeft(2, '0');
    return '$day-$month-${uploadedAt.year}';
  }

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'Unknown',
      fileName: json['file_name'] as String? ?? 'Unknown.mp3',
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
      isPublic: json['is_public'] as bool? ?? false,
      genre: json['genre'] as String?,
      ownerId: json['owner_id'] as int?,
      artistUsername: json['artist_username'] as String?,
    );
  }
}
