import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../models/user.dart';

final apiServiceProvider = Provider((ref) => ApiService());

final songsProvider = FutureProvider<List<Song>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.fetchSongs();
});

final playlistsProvider = FutureProvider<List<Playlist>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.fetchPlaylists();
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<Song>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return [];
  
  final apiService = ref.watch(apiServiceProvider);
  return apiService.searchSongs(query);
});

final authStateProvider = StateProvider<User?>((ref) => null);
