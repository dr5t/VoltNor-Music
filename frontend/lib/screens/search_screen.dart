import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/providers.dart';
import '../services/audio_service.dart';
import '../widgets/add_to_playlist_sheet.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final resultsAsync = ref.watch(searchResultsProvider);
    final audioService = ref.watch(audioServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) {
                ref.read(searchQueryProvider.notifier).state = val;
              },
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Songs, Artists, or Albums...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(LucideIcons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: query.trim().isEmpty
                ? const Center(
                    child: Text(
                      'Search for your favorite tracks',
                      style: TextStyle(color: Colors.white54, fontSize: 16),
                    ),
                  )
                : resultsAsync.when(
                    data: (songs) {
                      if (songs.isEmpty) {
                        return const Center(child: Text('No results found'));
                      }
                      return ListView.builder(
                        itemCount: songs.length,
                        itemBuilder: (context, index) {
                          final song = songs[index];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                song.coverImage ?? 'https://via.placeholder.com/50',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(
                                  width: 50, height: 50, color: Colors.grey[800],
                                  child: const Icon(LucideIcons.music, color: Colors.white54, size: 20),
                                ),
                              ),
                            ),
                            title: Text(song.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(song.artist, style: const TextStyle(color: Colors.white70)),
                            trailing: IconButton(
                              icon: const Icon(LucideIcons.moreVertical, color: Colors.white54),
                              onPressed: () {
                                showAddToPlaylistSheet(context, song);
                              },
                            ),
                            onTap: () {
                              audioService.playQueue(songs, initialIndex: index);
                            },
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
          ),
        ],
      ),
    );
  }
}
