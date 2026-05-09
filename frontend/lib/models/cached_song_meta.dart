import 'package:hive/hive.dart';

class CachedSongMeta {
  final String songId;
  final String title;
  final String artist;
  final String? album;
  final String? coverImage;
  final String originalUrl;
  String filePath;
  int playCount;
  DateTime lastPlayed;
  DateTime cachedAt;
  int fileSizeBytes;
  bool isExplicitDownload;

  CachedSongMeta({
    required this.songId,
    required this.title,
    required this.artist,
    this.album,
    this.coverImage,
    required this.originalUrl,
    required this.filePath,
    this.playCount = 1,
    DateTime? lastPlayed,
    DateTime? cachedAt,
    this.fileSizeBytes = 0,
    this.isExplicitDownload = false,
  })  : lastPlayed = lastPlayed ?? DateTime.now(),
        cachedAt = cachedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'songId': songId,
        'title': title,
        'artist': artist,
        'album': album,
        'coverImage': coverImage,
        'originalUrl': originalUrl,
        'filePath': filePath,
        'playCount': playCount,
        'lastPlayed': lastPlayed.toIso8601String(),
        'cachedAt': cachedAt.toIso8601String(),
        'fileSizeBytes': fileSizeBytes,
        'isExplicitDownload': isExplicitDownload,
      };

  factory CachedSongMeta.fromMap(Map<dynamic, dynamic> map) {
    return CachedSongMeta(
      songId: map['songId'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String?,
      coverImage: map['coverImage'] as String?,
      originalUrl: map['originalUrl'] as String,
      filePath: map['filePath'] as String,
      playCount: map['playCount'] as int? ?? 1,
      lastPlayed: DateTime.parse(map['lastPlayed'] as String),
      cachedAt: DateTime.parse(map['cachedAt'] as String),
      fileSizeBytes: map['fileSizeBytes'] as int? ?? 0,
      isExplicitDownload: map['isExplicitDownload'] as bool? ?? false,
    );
  }
}
