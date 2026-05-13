import 'package:just_audio/just_audio.dart';

void main() {
  final player = AudioPlayer();
  // Try to find move methods
  print('Has move: ${player.move != null}'); // No
}
