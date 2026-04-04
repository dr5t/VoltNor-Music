import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/providers.dart';
import '../services/audio_service.dart';
import '../widgets/add_to_playlist_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsyncValue = ref.watch(songsProvider);
    final audioService = ref.watch(audioServiceProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Discover', style: TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF7A5AF8), Color(0xFF161622)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(LucideIcons.music, size: 80, color: Colors.white24),
                ),
              ),
            ),
          ),
          songsAsyncValue.when(
            data: (songs) {
              if (songs.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: Text('No songs found')),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final song = songs[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              song.coverImage ?? 'https://via.placeholder.com/150',
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, traces) => Container(
                                width: 56, height: 56, color: Colors.grey[800],
                                child: const Icon(LucideIcons.music, color: Colors.white54),
                              ),
                            ),
                          ),
                          title: Text(song.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(song.artist, style: const TextStyle(color: Colors.white70)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(LucideIcons.playCircle, color: Color(0xFF7A5AF8), size: 32),
                                onPressed: () {
                                  audioService.playQueue(songs, initialIndex: index);
                                },
                              ),
                              IconButton(
                                icon: const Icon(LucideIcons.moreVertical, color: Colors.white54),
                                onPressed: () {
                                  // Show add to playlist sheet
                                  showAddToPlaylistSheet(context, song);
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            audioService.playQueue(songs, initialIndex: index);
                          },
                        ),
                      );
                    },
                    childCount: songs.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
            error: (err, stack) => SliverFillRemaining(child: Center(child: Text('Error: $err'))),
          ),
        ],
      ),
    );
  }
}
