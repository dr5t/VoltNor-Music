import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class LocalAudioService {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<bool> checkAndRequestPermissions() async {
    if (Platform.isIOS) {
      final status = await Permission.mediaLibrary.request();
      return status.isGranted;
    }

    if (Platform.isAndroid) {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      
      if (deviceInfo.version.sdkInt >= 33) {
        final status = await Permission.audio.request();
        return status.isGranted;
      } else {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    
    return false;
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }

  Future<List<SongModel>> fetchLocalSongs() async {
    // We only want .mp3 and .wav as requested.
    // By default on_audio_query returns multiple formats, 
    // we'll filter them manually if needed, but on_audio_query 
    // usually handles basic metadata.
    
    List<SongModel> songs = await _audioQuery.querySongs(
      sortType: null,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    // Precise filtering for .mp3 and .wav
    return songs.where((song) {
      final extension = song.fileExtension.toLowerCase();
      return extension == 'mp3' || extension == 'wav';
    }).toList();
  }

  Future<bool> isPermanentlyDenied() async {
    if (Platform.isIOS) {
      return await Permission.mediaLibrary.isPermanentlyDenied;
    }
    
    if (Platform.isAndroid) {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      if (deviceInfo.version.sdkInt >= 33) {
        return await Permission.audio.isPermanentlyDenied;
      } else {
        return await Permission.storage.isPermanentlyDenied;
      }
    }
    
    return false;
  }

  Future<bool> hasPermissions() async {
    if (Platform.isIOS) {
      return await Permission.mediaLibrary.isGranted;
    }
    
    if (Platform.isAndroid) {
      final deviceInfo = await DeviceInfoPlugin().androidInfo;
      if (deviceInfo.version.sdkInt >= 33) {
        return await Permission.audio.isGranted;
      } else {
        return await Permission.storage.isGranted;
      }
    }
    
    return false;
  }
}
