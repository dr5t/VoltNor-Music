class Song {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final int? duration;
  final String fileUrl;
  final String? coverImage;
  final bool isLocal;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.duration,
    required this.fileUrl,
    this.coverImage,
    this.isLocal = false,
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
  factory Song.fromSongModel(dynamic songModel) {
    // songModel is expected to be on_audio_query's SongModel
    return Song(
      id: songModel.id.toString(),
      title: songModel.title,
      artist: songModel.artist ?? 'Unknown Artist',
      album: songModel.album,
      duration: songModel.duration,
      fileUrl: songModel.data, // This is the file path on device
      isLocal: true,
      coverImage: null, // We'll handle artwork separately if needed
    );
  }
}
