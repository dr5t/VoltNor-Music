import 'song.dart';

class Playlist {
  final String id;
  final String name;
  final String userId;
  final List<Song> songs;

  Playlist({
    required this.id,
    required this.name,
    required this.userId,
    required this.songs,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    var songsList = json['songs'] as List? ?? [];
    List<Song> parsedSongs = [];
    for (var s in songsList) {
      if (s is Map<String, dynamic>) {
        parsedSongs.add(Song.fromJson(s));
      } else if (s is String) {
        // If it's just an ID, we might not be able to parse it perfectly as a Song,
        // but we'll try to handle it. Usually backend should populate.
      }
    }
    return Playlist(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      userId: json['user_id'] ?? '',
      songs: parsedSongs,
    );
  }
}
