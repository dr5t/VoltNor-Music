import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/api_service.dart';
import '../services/local_audio_service.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../models/user.dart';

final apiServiceProvider = Provider((ref) => ApiService());

final localAudioServiceProvider = Provider((ref) => LocalAudioService());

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

final playlistsProvider = FutureProvider<List<Playlist>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.fetchPlaylists();
});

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

class AuthState extends Notifier<User?> {
  @override
  User? build() => null;
  void update(User? user) => state = user;
}

final authStateProvider = NotifierProvider<AuthState, User?>(AuthState.new);
