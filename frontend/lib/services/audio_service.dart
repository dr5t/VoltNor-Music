import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import 'cache_service.dart';

// A service class to interact with AudioPlayer and expose higher-level song context
class AudioService {
  final AudioPlayer _player;
  final CacheService _cacheService;
  // ignore: deprecated_member_use
  ConcatenatingAudioSource? _playlist;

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
    // ignore: deprecated_member_use
    _playlist = ConcatenatingAudioSource(
      children: songs.map((s) {
        return AudioSource.uri(
          s.playbackUri,
          tag: s.toMediaItem(),
        );
      }).toList(),
    );

    await _player.setAudioSource(_playlist!, initialIndex: initialIndex, initialPosition: Duration.zero);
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

  Future<void> setShuffleModeEnabled(bool enabled) => _player.setShuffleModeEnabled(enabled);
  Future<void> setLoopMode(LoopMode loopMode) => _player.setLoopMode(loopMode);

  Stream<bool> get shuffleModeEnabledStream => _player.shuffleModeEnabledStream;
  Stream<LoopMode> get loopModeStream => _player.loopModeStream;
  Stream<SequenceState?> get sequenceStateStream => _player.sequenceStateStream;

  Future<void> moveQueueItem(int oldIndex, int newIndex) async {
    if (_playlist != null) {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      await _playlist!.move(oldIndex, newIndex);
      final song = currentQueue.removeAt(oldIndex);
      currentQueue.insert(newIndex, song);
    }
  }

  Future<void> removeQueueItem(int index) async {
    if (_playlist != null) {
      await _playlist!.removeAt(index);
      currentQueue.removeAt(index);
    }
  }
}

// Provides current position, buffered position, and total duration
class PositionData {
  final Duration position;
  final Duration bufferedPosition;
  final Duration duration;

  PositionData(this.position, this.bufferedPosition, this.duration);
}
