import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../models/user.dart';

class ApiService {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  ApiService()
      : _dio = Dio(BaseOptions(
          baseUrl: 'http://localhost:5000',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        )),
        _storage = const FlutterSecureStorage() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        return handler.next(e);
      },
    ));
  }

  // Auth Methods
  Future<User> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    final token = response.data['token'];
    final userData = response.data['user'];

    if (token != null) {
      await _storage.write(key: 'token', value: token);
    }
    if (userData != null) {
      await _storage.write(key: 'user', value: jsonEncode(userData));
    }

    return User.fromJson(userData);
  }

  Future<User> signup(String name, String email, String password) async {
    final response = await _dio.post('/auth/signup', data: {
      'name': name,
      'email': email,
      'password': password,
    });

    final token = response.data['token'];
    final userData = response.data['user'];

    if (token != null) {
      await _storage.write(key: 'token', value: token);
    }
    if (userData != null) {
      await _storage.write(key: 'user', value: jsonEncode(userData));
    }

    return User.fromJson(userData);
  }

  Future<User?> fetchMe() async {
    try {
      final response = await _dio.get('/auth/me');
      final userData = response.data['user'];
      if (userData != null) {
        await _storage.write(key: 'user', value: jsonEncode(userData));
        return User.fromJson(userData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<User?> getStoredUser() async {
    final userJson = await _storage.read(key: 'user');
    if (userJson != null) {
      try {
        return User.fromJson(jsonDecode(userJson));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'token');
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'user');
  }

  Future<Map<String, dynamic>> promoteUser(String email) async {
    final response = await _dio.post('/auth/promote-test-user', data: {'email': email});
    return response.data;
  }

  // Songs Methods
  Future<List<Song>> fetchSongs() async {
    final response = await _dio.get('/songs');
    final List<dynamic> data = response.data;
    return data.map((json) => Song.fromJson(json)).toList();
  }

  Future<Song> fetchSongById(String id) async {
    final response = await _dio.get('/songs/$id');
    return Song.fromJson(response.data);
  }

  Future<List<Song>> searchSongs(String query) async {
    final response = await _dio.get('/songs/search?q=$query');
    final List<dynamic> data = response.data;
    return data.map((json) => Song.fromJson(json)).toList();
  }

  // Playlists Methods
  Future<List<Playlist>> fetchPlaylists() async {
    final response = await _dio.get('/playlist');
    final List<dynamic> data = response.data;
    return data.map((json) => Playlist.fromJson(json)).toList();
  }

  Future<Playlist> createPlaylist(String name) async {
    final response = await _dio.post('/playlist', data: {'name': name});
    return Playlist.fromJson(response.data);
  }

  Future<Playlist> addSongToPlaylist(String playlistId, String songId) async {
    final response = await _dio.post('/playlist/$playlistId/add-song', data: {'song_id': songId});
    return Playlist.fromJson(response.data);
  }

  // Admin Methods — Add songs by link
  Future<Song> addSong({
    required String title,
    required String artist,
    required String fileUrl,
    String? coverImage,
    String? album,
    String? genre,
    int? duration,
  }) async {
    final response = await _dio.post('/songs/add', data: {
      'title': title,
      'artist': artist,
      'file_url': fileUrl,
      if (coverImage != null) 'cover_image': coverImage,
      if (album != null) 'album': album,
      if (genre != null) 'genre': genre,
      if (duration != null) 'duration': duration,
    });
    return Song.fromJson(response.data);
  }

  Future<Map<String, dynamic>> addSongsBulk(List<Map<String, dynamic>> songs) async {
    final response = await _dio.post('/songs/add-bulk', data: {'songs': songs});
    return response.data;
  }

  Future<void> deleteSong(String id) async {
    await _dio.delete('/songs/$id');
  }

  Future<Song> updateSong(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/songs/$id', data: data);
    return Song.fromJson(response.data);
  }

  Future<Map<String, dynamic>> fetchStats() async {
    final response = await _dio.get('/songs/stats');
    return response.data;
  }
}
