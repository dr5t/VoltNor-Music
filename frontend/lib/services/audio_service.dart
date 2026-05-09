import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';
import 'package:rxdart/rxdart.dart';
import '../models/song.dart';
import 'cache_service.dart';

// Provides a global singleton AudioPlayer
final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  
  // Listen to song changes to trigger background caching and recently played
  player.sequenceStateStream.listen((state) {
    if (state != null && state.currentSource != null) {
      final mediaItem = state.currentSource!.tag as MediaItem;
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

// A service class to interact with AudioPlayer and expose higher-level song context
class AudioService {
  final AudioPlayer _player;
  final CacheService _cacheService;

  AudioService(this._player, this._cacheService);

  Song? currentSong;
  List<Song> currentQueue = [];

  // Play a list of songs starting from a specific index
  Future<void> playQueue(List<Song> songs, {int initialIndex = 0}) async {
    currentQueue = songs;
    currentSong = songs[initialIndex];

    // Resolve local paths for all songs in the queue
    for (final song in songs) {
      if (!song.isLocal && song.localCachePath == null) {
        final cached = await _cacheService.getCachedPath(song.id);
        if (cached != null) {
          song.localCachePath = cached;
        }
      }
    }

    // Create an AudioSource using the best available URI
    final playlist = ConcatenatingAudioSource(
      children: songs.map((s) {
        return AudioSource.uri(
          s.playbackUri,
          tag: s.toMediaItem(),
        );
      }).toList(),
    );

    await _player.setAudioSource(playlist, initialIndex: initialIndex, initialPosition: Duration.zero);
    await _player.play();

    // Record the play event for caching
    _cacheService.onSongPlayed(songs[initialIndex]);
  }

  Future<void> playSong(Song song) async {
    await playQueue([song]);
  }

  /* Expose common player controls */
  Future<void> play() => _player.play();
  Future<void> pause() => _player.pause();
  Future<void> seek(Duration position) => _player.seek(position);
  Future<void> skipToNext() => _player.seekToNext();
  Future<void> skipToPrevious() => _player.seekToPrevious();
}

final audioServiceProvider = Provider<AudioService>((ref) {
  return AudioService(
    ref.watch(audioPlayerProvider),
    ref.watch(cacheServiceProvider),
  );
});

final cacheServiceProvider = Provider<CacheService>((ref) {
  return CacheService();
});

// We can expose the current playing song through a stream derived from just_audio's sequenceStateStream
final currentSongProvider = StreamProvider<Song?>((ref) {
  final player = ref.watch(audioPlayerProvider);
  return player.sequenceStateStream.map((state) {
    if (state.sequence.isEmpty) return null;
    final tag = state.currentSource?.tag;
    if (tag is MediaItem) {
      return Song.fromMediaItem(tag);
    }
    return null;
  });
});

// Provides current position, buffered position, and total duration
class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData(this.position, this.bufferedPosition, this.duration);
}

final positionDataProvider = StreamProvider<PositionData>((ref) {
  final player = ref.watch(audioPlayerProvider);
  return Rx.combineLatest3<Duration, Duration, Duration?, PositionData>(
      player.positionStream,
      player.bufferedPositionStream,
      player.durationStream,
      (position, bufferedPosition, duration) => PositionData(
          position, bufferedPosition, duration ?? Duration.zero));
});
