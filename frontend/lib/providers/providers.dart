import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart' as audio_pkg;
import 'package:rxdart/rxdart.dart';
import '../models/cached_song_meta.dart';
import '../services/api_service.dart';
import '../services/local_audio_service.dart';
import '../services/download_service.dart';
import '../services/audio_service.dart';
import '../services/cache_service.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../models/user.dart';

final apiServiceProvider = Provider((ref) => ApiService());

final localAudioServiceProvider = Provider((ref) => LocalAudioService());

final downloadServiceProvider = Provider<DownloadService>((ref) {
  final service = DownloadService();
  ref.onDispose(() => service.dispose());
  return service;
});

final cacheServiceProvider = Provider((ref) => CacheService());

// -- Audio Providers --

final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  
  // Listen to song changes to trigger background caching and recently played
  player.sequenceStateStream.listen((state) {
    if (state.currentSource != null) {
      final mediaItem = state.currentSource!.tag as audio_pkg.MediaItem;
      final song = Song.fromMediaItem(mediaItem);
      
      final cacheService = ref.read(cacheServiceProvider);
      cacheService.onSongPlayed(song);

      // Record in recently played history
      ref.read(recentlyPlayedProvider.notifier).addToHistory(song);
    }
  });

  ref.onDispose(() => player.dispose());
  return player;
});

final audioServiceProvider = Provider<AudioService>((ref) {
  return AudioService(
    ref.watch(audioPlayerProvider),
    ref.watch(cacheServiceProvider),
  );
});

final currentSongProvider = StreamProvider<Song?>((ref) {
  final player = ref.watch(audioPlayerProvider);
  return player.sequenceStateStream.map((state) {
    if (state.sequence.isEmpty) return null;
    final tag = state.currentSource?.tag;
    if (tag is audio_pkg.MediaItem) {
      return Song.fromMediaItem(tag);
    }
    return null;
  });
});

final positionDataProvider = StreamProvider<PositionData>((ref) {
  final player = ref.watch(audioPlayerProvider);
  return Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
      player.positionStream,
      player.bufferedPositionStream,
      player.durationStream,
      (position, bufferedPosition, duration) => PositionData(
          position, bufferedPosition, duration ?? Duration.zero));
});

final songsProvider = FutureProvider<List<Song>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.fetchSongs();
});

final localSongsProvider = FutureProvider<List<SongModel>>((ref) async {
  final service = ref.watch(localAudioServiceProvider);
  final hasPermission = await service.hasPermissions();
  if (!hasPermission) return [];
  return service.fetchLocalSongs();
});

final permissionStateProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(localAudioServiceProvider);
  return service.hasPermissions();
});

// Redundant playlistsProvider removed, using AsyncNotifier version at bottom.

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';
  void update(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQuery, String>(SearchQuery.new);

final searchResultsProvider = FutureProvider<List<Song>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];
  
  final apiService = ref.watch(apiServiceProvider);
  return apiService.searchSongs(query);
});

class AuthState extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    final api = ref.read(apiServiceProvider);
    final stored = await api.getStoredUser();
    if (stored != null) {
      final fresh = await api.fetchMe();
      return fresh ?? stored;
    }
    return null;
  }

  void setUser(User user) {
    state = AsyncValue.data(user);
  }

  Future<void> logout() async {
    final api = ref.read(apiServiceProvider);
    await api.logout();
    state = const AsyncValue.data(null);
  }

  bool get isAdmin {
    return state.asData?.value?.isAdmin ?? false;
  }
}

final authStateProvider = AsyncNotifierProvider<AuthState, User?>(AuthState.new);

// -- Offline & Download Providers --

/// Provides the list of explicitly downloaded songs.
final downloadedSongsProvider = FutureProvider<List<Song>>((ref) async {
  final downloadService = ref.watch(downloadServiceProvider);
  return downloadService.getDownloadedSongs();
});

/// Provides the list of all cached (auto-cached) songs.
final cachedSongsProvider = FutureProvider<List<Song>>((ref) async {
  final cacheService = ref.watch(cacheServiceProvider);
  final b = await cacheService.box;
  // We don't watch the box here because it's a FutureProvider, 
  // but we could use a StreamProvider to watch the box.
  final songs = <Song>[];
  for (var key in b.keys) {
    final data = b.get(key);
    if (data != null) {
      final meta = CachedSongMeta.fromMap(Map<String, dynamic>.from(data));
      if (!meta.isExplicitDownload) {
        songs.add(Song(
          id: meta.songId,
          title: meta.title,
          artist: meta.artist,
          album: meta.album ?? '',
          genre: '',
          fileUrl: meta.originalUrl,
          coverImage: meta.coverImage ?? '',
          duration: 0,
          isLocal: false,
        ));
      }
    }
  }
  return songs;
});

/// Provides a stream of connectivity status.
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

/// Quick boolean indicating whether the device is currently offline.
final isOfflineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.when(
    data: (results) => results.isEmpty || results.every((r) => r == ConnectivityResult.none),
    loading: () => false,
    error: (_, _) => false,
  );
});

/// Check if a specific song is downloaded.
final isSongDownloadedProvider = FutureProvider.family<bool, String>((ref, songId) async {
  final downloadService = ref.watch(downloadServiceProvider);
  return downloadService.isDownloaded(songId);
});

/// Check if a specific song is cached (either downloaded or auto-cached).
final isSongCachedProvider = FutureProvider.family<bool, String>((ref, songId) async {
  final cacheService = ref.watch(cacheServiceProvider);
  final path = await cacheService.getCachedPath(songId);
  return path != null;
});

/// Check if a specific song is currently being caching in the background.
final isSongCachingProvider = StreamProvider.family<bool, String>((ref, songId) {
  final cacheService = ref.watch(cacheServiceProvider);
  return cacheService.cachingStream.map((set) => set.contains(songId));
});

// -- User Library Providers --

class LikedSongsNotifier extends AsyncNotifier<List<Song>> {
  @override
  Future<List<Song>> build() async {
    final api = ref.watch(apiServiceProvider);
    final user = ref.watch(authStateProvider);
    if (user.asData?.value == null) return [];
    try {
      return await api.fetchLikedSongs();
    } catch (e) {
      return [];
    }
  }

  Future<void> toggleLike(Song song) async {
    final api = ref.read(apiServiceProvider);
    final currentSongs = state.asData?.value ?? [];
    final isLiked = currentSongs.any((s) => s.id == song.id);

    // Optimistic update
    if (isLiked) {
      state = AsyncValue.data(currentSongs.where((s) => s.id != song.id).toList());
    } else {
      state = AsyncValue.data([song, ...currentSongs]);
    }

    try {
      await api.toggleLikeSong(song.id, !isLiked);
    } catch (e) {
      // Revert on error
      ref.invalidateSelf();
    }
  }
}

final likedSongsProvider = AsyncNotifierProvider<LikedSongsNotifier, List<Song>>(LikedSongsNotifier.new);

class RecentlyPlayedNotifier extends AsyncNotifier<List<Song>> {
  @override
  Future<List<Song>> build() async {
    final api = ref.watch(apiServiceProvider);
    final user = ref.watch(authStateProvider);
    if (user.asData?.value == null) return [];
    try {
      return await api.fetchRecentlyPlayed();
    } catch (e) {
      return [];
    }
  }

  Future<void> addToHistory(Song song) async {
    final api = ref.read(apiServiceProvider);
    try {
      await api.addToRecentlyPlayed(song.id);
      ref.invalidateSelf();
    } catch (e) {
      // Log or ignore
    }
  }
}

final recentlyPlayedProvider = AsyncNotifierProvider<RecentlyPlayedNotifier, List<Song>>(RecentlyPlayedNotifier.new);

class PlaylistsNotifier extends AsyncNotifier<List<Playlist>> {
  @override
  Future<List<Playlist>> build() async {
    final api = ref.watch(apiServiceProvider);
    final user = ref.watch(authStateProvider);
    if (user.asData?.value == null) return [];
    try {
      return await api.fetchPlaylists();
    } catch (e) {
      return [];
    }
  }

  Future<void> createPlaylist(String name) async {
    final api = ref.read(apiServiceProvider);
    try {
      await api.createPlaylist(name);
      ref.invalidateSelf();
    } catch (e) {
      // Log error
    }
  }

  Future<void> deletePlaylist(String id) async {
    final api = ref.read(apiServiceProvider);
    try {
      await api.deletePlaylist(id);
      ref.invalidateSelf();
    } catch (e) {
      // Log error
    }
  }

  Future<void> addSongToPlaylist(String playlistId, Song song) async {
    final api = ref.read(apiServiceProvider);
    try {
      await api.addSongToPlaylist(playlistId, song.id);
      ref.invalidateSelf();
    } catch (e) {
      // Log error
    }
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final api = ref.read(apiServiceProvider);
    try {
      await api.removeSongFromPlaylist(playlistId, songId);
      ref.invalidateSelf();
    } catch (e) {
      // Log error
    }
  }
}

final playlistsProvider = AsyncNotifierProvider<PlaylistsNotifier, List<Playlist>>(PlaylistsNotifier.new);

// -- Player State Providers --

final shuffleModeProvider = StreamProvider<bool>((ref) {
  final audioService = ref.watch(audioServiceProvider);
  return audioService.shuffleModeEnabledStream;
});

final loopModeProvider = StreamProvider<LoopMode>((ref) {
  final audioService = ref.watch(audioServiceProvider);
  return audioService.loopModeStream;
});

final sequenceStateProvider = StreamProvider<SequenceState?>((ref) {
  final audioService = ref.watch(audioServiceProvider);
  return audioService.sequenceStateStream;
});

// -- Music Content Providers --

final recommendationsProvider = FutureProvider<List<Song>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  final user = ref.watch(authStateProvider);
  if (user.asData?.value == null) return [];
  return api.fetchRecommendations();
});

final newReleasesProvider = FutureProvider<List<Song>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  // For now, just fetch all songs as "new releases" or sort by date if available
  final songs = await api.fetchSongs();
  return songs.take(10).toList();
});
