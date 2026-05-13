import 'package:just_audio/just_audio.dart';

void main() {
  final player = AudioPlayer();
  // Check if setAudioSources exists
  print('Has setAudioSources: ${player.setAudioSources != null}');
}
