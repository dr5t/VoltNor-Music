class Song {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final int? duration;
  final String fileUrl;
  final String? coverImage;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.duration,
    required this.fileUrl,
    this.coverImage,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      artist: json['artist'] ?? '',
      album: json['album'],
      duration: json['duration'],
      fileUrl: json['file_url'] ?? '',
      coverImage: json['cover_image'],
    );
  }
}
