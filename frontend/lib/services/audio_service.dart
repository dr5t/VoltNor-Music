import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import '../models/song.dart';

// Provides a global singleton AudioPlayer
final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(() => player.dispose());
  return player;
});

// A service class to interact with AudioPlayer and expose higher-level song context
class AudioService {
  final AudioPlayer _player;

  AudioService(this._player);

  Song? currentSong;
  List<Song> currentQueue = [];

  // Play a list of songs starting from a specific index
  Future<void> playQueue(List<Song> songs, {int initialIndex = 0}) async {
    currentQueue = songs;
    currentSong = songs[initialIndex];
    
    // Create an AudioSource from the URL.
    final playlist = ConcatenatingAudioSource(
      children: songs.map((s) {
        final uri = s.isLocal ? Uri.file(s.fileUrl) : Uri.parse(s.fileUrl);
        return AudioSource.uri(
          uri,
          tag: s,
        );
      }).toList(),
    );

    await _player.setAudioSource(playlist, initialIndex: initialIndex, initialPosition: Duration.zero);
    await _player.play();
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
  return AudioService(ref.watch(audioPlayerProvider));
});

// We can expose the current playing song through a stream derived from just_audio's sequenceStateStream
final currentSongProvider = StreamProvider<Song?>((ref) {
  final player = ref.watch(audioPlayerProvider);
  return player.sequenceStateStream.map((state) {
    if (state.sequence.isEmpty) return null;
    return state.currentSource?.tag as Song?;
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
