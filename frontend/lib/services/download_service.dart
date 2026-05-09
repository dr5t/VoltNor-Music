import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song.dart';
import '../models/cached_song_meta.dart';

class DownloadProgress {
  final String songId;
  final double progress; // 0.0 to 1.0
  final bool isComplete;
  final String? error;

  DownloadProgress({
    required this.songId,
    this.progress = 0.0,
    this.isComplete = false,
    this.error,
  });
}

class DownloadService {
  static const String _boxName = 'cached_songs'; // shared with CacheService
  final Dio _dio = Dio();

  Box? _box;

  final _progressController = StreamController<DownloadProgress>.broadcast();
  Stream<DownloadProgress> get progressStream => _progressController.stream;

  // Track currently downloading songs
  final Set<String> _activeDownloads = {};

  Future<Box> get box async {
    _box ??= await Hive.openBox(_boxName);
    return _box!;
  }

  /// Downloads a song to permanent storage.
  Future<void> downloadSong(Song song) async {
    if (song.isLocal || song.fileUrl.isEmpty) return;
    if (_activeDownloads.contains(song.id)) return; // Already downloading

    _activeDownloads.add(song.id);

    try {
      final downloadDir = await _getDownloadDirectory();
      final ext = _extractExtension(song.fileUrl);
      final filePath = '${downloadDir.path}/${song.id}$ext';

      // Check if already downloaded
      if (File(filePath).existsSync()) {
        _progressController.add(DownloadProgress(
          songId: song.id,
          progress: 1.0,
          isComplete: true,
        ));
        _activeDownloads.remove(song.id);
        return;
      }

      await _dio.download(
        song.fileUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            _progressController.add(DownloadProgress(
              songId: song.id,
              progress: received / total,
            ));
          }
        },
      );

      final fileSize = File(filePath).lengthSync();

      // Save metadata as explicit download
      final b = await box;
      final meta = CachedSongMeta(
        songId: song.id,
        title: song.title,
        artist: song.artist,
        album: song.album,
        coverImage: song.coverImage,
        originalUrl: song.fileUrl,
        filePath: filePath,
        playCount: 1,
        fileSizeBytes: fileSize,
        isExplicitDownload: true,
      );
      await b.put(song.id, meta.toMap());

      _progressController.add(DownloadProgress(
        songId: song.id,
        progress: 1.0,
        isComplete: true,
      ));
    } catch (e) {
      _progressController.add(DownloadProgress(
        songId: song.id,
        error: e.toString(),
      ));
    } finally {
      _activeDownloads.remove(song.id);
    }
  }

  /// Deletes a downloaded song from permanent storage.
  Future<void> deleteDownload(String songId) async {
    final b = await box;
    final data = b.get(songId);
    if (data == null) return;

    final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
    if (!meta.isExplicitDownload) return; // Don't touch cache-only entries

    try {
      final file = File(meta.filePath);
      if (await file.exists()) await file.delete();
    } catch (_) {}

    await b.delete(songId);
  }

  /// Returns all explicitly downloaded songs as Song objects.
  Future<List<Song>> getDownloadedSongs() async {
    final b = await box;
    final songs = <Song>[];

    for (final key in b.keys) {
      final data = b.get(key);
      if (data == null) continue;
      final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
      if (!meta.isExplicitDownload) continue;

      // Verify the file still exists
      if (!File(meta.filePath).existsSync()) {
        await b.delete(key);
        continue;
      }

      songs.add(Song(
        id: meta.songId,
        title: meta.title,
        artist: meta.artist,
        album: meta.album,
        coverImage: meta.coverImage,
        fileUrl: meta.originalUrl,
        localCachePath: meta.filePath,
      ));
    }

    return songs;
  }

  /// Quick check if a song is explicitly downloaded.
  Future<bool> isDownloaded(String songId) async {
    final b = await box;
    final data = b.get(songId);
    if (data == null) return false;
    final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
    if (!meta.isExplicitDownload) return false;
    return File(meta.filePath).existsSync();
  }

  /// Check if a song is currently being downloaded.
  bool isDownloading(String songId) => _activeDownloads.contains(songId);

  Future<Directory> _getDownloadDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${appDir.path}/downloads');
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    return downloadDir;
  }

  String _extractExtension(String url) {
    try {
      final uri = Uri.parse(url);
      final path = uri.path;
      final lastDot = path.lastIndexOf('.');
      if (lastDot != -1) {
        final ext = path.substring(lastDot);
        if (ext.length <= 5) return ext;
      }
    } catch (_) {}
    return '.mp3';
  }

  void dispose() {
    _progressController.close();
  }
}
