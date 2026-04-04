import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../models/song.dart';
import '../models/playlist.dart';

class ApiService {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  ApiService()
      : _dio = Dio(BaseOptions(
          baseUrl: 'http://localhost:5000', // Update according to actual backend URL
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
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    
    if (response.data['token'] != null) {
      await _storage.write(key: 'token', value: response.data['token']);
    }
    return response.data;
  }

  Future<Map<String, dynamic>> signup(String name, String email, String password) async {
    final response = await _dio.post('/auth/signup', data: {
      'name': name,
      'email': email,
      'password': password,
    });
    
    if (response.data['token'] != null) {
      await _storage.write(key: 'token', value: response.data['token']);
    }
    return response.data;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'token');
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
}
