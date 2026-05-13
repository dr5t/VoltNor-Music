import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/song.dart';
import '../models/cached_song_meta.dart';

class CacheService {
  static const String _boxName = 'cached_songs';
  static const int maxCacheSizeMB = 500;
  static const int minPlayCountToKeep = 3;
  static const int staleDaysThreshold = 7;

  final Dio _dio = Dio();
  Box? _box;

  // Track currently caching songs (background auto-cache)
  final Set<String> _activeCaching = {};
  final _cachingController = StreamController<Set<String>>.broadcast();
  Stream<Set<String>> get cachingStream => _cachingController.stream;

  Future<Box> get box async {
    _box ??= await Hive.openBox(_boxName);
    return _box!;
  }

  /// Called every time a song starts playing.
  /// Increments play count and triggers caching if not already cached.
  Future<void> onSongPlayed(Song song) async {
    if (song.isLocal) return; // Don't cache local device songs

    final b = await box;
    final existing = b.get(song.id);

    if (existing != null) {
      final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(existing));
      meta.playCount++;
      meta.lastPlayed = DateTime.now();
      await b.put(song.id, meta.toMap());
      
      // Trigger background caching if threshold reached (3 listens)
      final file = File(meta.filePath);
      if (!file.existsSync() && meta.playCount >= 3) {
        _cacheInBackground(song);
      }
    } else {
      // First listen — record play but don't download yet (to respect "listens too much" requirement)
      final meta = CachedSongMeta(
        songId: song.id,
        title: song.title,
        artist: song.artist,
        originalUrl: song.fileUrl,
        filePath: '', // No file yet
        playCount: 1,
        lastPlayed: DateTime.now(),
      );
      await b.put(song.id, meta.toMap());
    }
  }

  /// Downloads and caches the audio file to the temp/cache directory.
  Future<void> _cacheInBackground(Song song) async {
    if (song.isLocal || song.fileUrl.isEmpty) return;
    if (_activeCaching.contains(song.id)) return;

    _activeCaching.add(song.id);
    _cachingController.add(Set.from(_activeCaching));

    try {
      final cacheDir = await _getCacheDirectory();
      final ext = _extractExtension(song.fileUrl);
      final filePath = '${cacheDir.path}/${song.id}$ext';

      // Don't re-download if file already exists
      if (File(filePath).existsSync()) {
        await _saveMeta(song, filePath);
        return;
      }

      await _dio.download(song.fileUrl, filePath);

      final fileSize = File(filePath).lengthSync();
      await _saveMeta(song, filePath, fileSize: fileSize);

      // After caching, check if we need to evict
      await evictStaleCache();
    } catch (e) {
      // Silently fail — caching is best-effort
    } finally {
      _activeCaching.remove(song.id);
      _cachingController.add(Set.from(_activeCaching));
    }
  }

  /// Returns true if the song is currently being cached in the background.
  bool isCaching(String songId) => _activeCaching.contains(songId);

  Future<void> _saveMeta(Song song, String filePath, {int fileSize = 0}) async {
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
      isExplicitDownload: false,
    );
    await b.put(song.id, meta.toMap());
  }

  /// Returns the local file path if the song is cached (and the file exists), or null.
  Future<String?> getCachedPath(String songId) async {
    final b = await box;
    final data = b.get(songId);
    if (data == null) return null;

    final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
    final file = File(meta.filePath);
    if (await file.exists()) return meta.filePath;

    // File was cleaned up by OS — remove stale metadata
    await b.delete(songId);
    return null;
  }

  /// Get the metadata for a song if it exists in the cache.
  Future<CachedSongMeta?> getMeta(String songId) async {
    final b = await box;
    final data = b.get(songId);
    if (data == null) return null;
    return CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
  }

  /// Evicts cached songs that are stale or when total cache exceeds the limit.
  /// Never evicts explicitly downloaded songs.
  Future<void> evictStaleCache() async {
    final b = await box;
    final now = DateTime.now();
    final keysToDelete = <String>[];
    int totalSize = 0;

    // Collect all cache entries
    final entries = <CachedSongMeta>[];
    for (final key in b.keys) {
      final data = b.get(key);
      if (data == null) continue;
      final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));

      // Never evict explicit downloads
      if (meta.isExplicitDownload) continue;

      entries.add(meta);
      totalSize += meta.fileSizeBytes;
    }

    // 1. Evict stale entries (low play count + old)
    for (final meta in entries) {
      final daysSinceLastPlay = now.difference(meta.lastPlayed).inDays;
      if (meta.playCount < minPlayCountToKeep && daysSinceLastPlay > staleDaysThreshold) {
        keysToDelete.add(meta.songId);
      }
    }

    // 2. If still over limit, evict by least-recently-played
    if (totalSize > maxCacheSizeMB * 1024 * 1024) {
      final remaining = entries.where((e) => !keysToDelete.contains(e.songId)).toList();
      remaining.sort((a, b) => a.lastPlayed.compareTo(b.lastPlayed)); // oldest first

      for (final meta in remaining) {
        if (totalSize <= maxCacheSizeMB * 1024 * 1024) break;
        keysToDelete.add(meta.songId);
        totalSize -= meta.fileSizeBytes;
      }
    }

    // Delete files and metadata
    for (final id in keysToDelete) {
      final data = b.get(id);
      if (data != null) {
        final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
        try {
          final file = File(meta.filePath);
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
      await b.delete(id);
    }
  }

  /// Returns total cache size in bytes (excluding explicit downloads).
  Future<int> getTotalCacheSize() async {
    final b = await box;
    int total = 0;
    for (final key in b.keys) {
      final data = b.get(key);
      if (data == null) continue;
      final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
      if (!meta.isExplicitDownload) {
        total += meta.fileSizeBytes;
      }
    }
    return total;
  }

  /// Clears all cached (non-downloaded) songs.
  Future<void> clearCache() async {
    final b = await box;
    final keysToDelete = <String>[];
    for (final key in b.keys) {
      final data = b.get(key);
      if (data == null) continue;
      final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
      if (!meta.isExplicitDownload) {
        try {
          final file = File(meta.filePath);
          if (await file.exists()) await file.delete();
        } catch (_) {}
        keysToDelete.add(meta.songId);
      }
    }
    for (final id in keysToDelete) {
      await b.delete(id);
    }
  }

  Future<Directory> _getCacheDirectory() async {
    final tempDir = await getTemporaryDirectory();
    final cacheDir = Directory('${tempDir.path}/audio_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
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
}
