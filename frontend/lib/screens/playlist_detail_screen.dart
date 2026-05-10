import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../widgets/glass_container.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  final String playlistId;

  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);

    return playlistsAsync.when(
      data: (playlists) {
        final playlist = playlists.firstWhere((p) => p.id == playlistId, 
            orElse: () => Playlist(id: '', name: 'Not Found', user_id: '', songs: []));

        if (playlist.id.isEmpty) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('Playlist not found')));
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(LucideIcons.trash2),
                onPressed: () => _confirmDelete(context, ref, playlist),
              )
            ],
          ),
          body: Stack(
            children: [
              // Background Gradient
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E1B4B), Color(0xFF0F172A), Colors.black],
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Header
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                colors: [const Color(0xFF7A5AF8), const Color(0xFF7A5AF8).withOpacity(0.5)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                )
                              ],
                            ),
                            child: const Icon(LucideIcons.listMusic, size: 80, color: Colors.white),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            playlist.name,
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${playlist.songs.length} songs',
                            style: const TextStyle(fontSize: 16, color: Colors.white70),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              if (playlist.songs.isNotEmpty) {
                                ref.read(audioServiceProvider).playQueue(playlist.songs);
                              }
                            },
                            icon: const Icon(LucideIcons.play),
                            label: const Text('Play All'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Songs List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: playlist.songs.length,
                        itemBuilder: (context, index) {
                          final song = playlist.songs[index];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                song.coverImage ?? 'https://via.placeholder.com/150',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(song.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(song.artist, style: const TextStyle(color: Colors.white70)),
                            trailing: IconButton(
                              icon: const Icon(LucideIcons.minusCircle, size: 20, color: Colors.white54),
                              onPressed: () => ref.read(playlistsProvider.notifier).removeSongFromPlaylist(playlist.id, song.id),
                            ),
                            onTap: () {
                              ref.read(audioServiceProvider).playQueue(playlist.songs, initialIndex: index);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Playlist playlist) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Playlist'),
        content: Text('Are you sure you want to delete "${playlist.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await ref.read(playlistsProvider.notifier).deletePlaylist(playlist.id);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                context.pop(); // Go back from detail screen
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
