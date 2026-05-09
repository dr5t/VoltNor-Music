import 'package:audio_service/audio_service.dart';

class Song {
  final String id;
  final String title;
  final String artist;
  final String? album;
  final int? duration;
  final String fileUrl;
  final String? coverImage;
  final String? genre;
  final bool isLocal;
  String? localCachePath;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.duration,
    required this.fileUrl,
    this.coverImage,
    this.genre,
    this.isLocal = false,
    this.localCachePath,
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
      genre: json['genre'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'duration': duration,
        'file_url': fileUrl,
        'cover_image': coverImage,
        'genre': genre,
        'is_local': isLocal,
      };

  factory Song.fromSongModel(dynamic songModel) {
    return Song(
      id: songModel.id.toString(),
      title: songModel.title,
      artist: songModel.artist ?? 'Unknown Artist',
      album: songModel.album,
      duration: songModel.duration,
      fileUrl: songModel.data,
      isLocal: true,
      coverImage: null,
    );
  }

  /// Returns the best URI for playback — local cache/download if available, otherwise the original URL.
  Uri get playbackUri {
    if (localCachePath != null) return Uri.file(localCachePath!);
    if (isLocal) return Uri.file(fileUrl);
    return Uri.parse(fileUrl);
  }
}
