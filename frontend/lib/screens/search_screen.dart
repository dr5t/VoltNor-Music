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
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Text(
                'Search & Explore',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                onChanged: (val) {
                  ref.read(searchQueryProvider.notifier).update(val);
                },
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Songs, Artists, or Albums...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(LucideIcons.search, color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF161622),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: query.trim().isEmpty
                  ? _buildExploreSection()
                  : _buildSearchResults(resultsAsync, audioService),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreSection() {
    final categories = [
      {'title': 'Pop', 'color': 0xFFF94B9F},
      {'title': 'Hip Hop', 'color': 0xFF7A5AF8},
      {'title': 'Rock', 'color': 0xFFE56A54},
      {'title': 'Electronic', 'color': 0xFF3DDA97},
      {'title': 'Jazz', 'color': 0xFFF9A826},
      {'title': 'Classical', 'color': 0xFF5C93FA},
      {'title': 'R&B', 'color': 0xFF9D65C9},
      {'title': 'Acoustic', 'color': 0xFFDE6D98},
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        const Text(
          'Browse All',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final cat = categories[index];
            return Container(
              decoration: BoxDecoration(
                color: Color(cat['color'] as int),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Color(cat['color'] as int).withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Text(
                cat['title'] as String,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 100), // padding for player
      ],
    );
  }

  Widget _buildSearchResults(AsyncValue resultsAsync, dynamic audioService) {
    return resultsAsync.when(
      data: (songs) {
        if (songs.isEmpty) {
          return const Center(child: Text('No results found', style: TextStyle(color: Colors.white54)));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100, left: 16, right: 16),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            return Container(
               margin: const EdgeInsets.only(bottom: 8),
               decoration: BoxDecoration(
                 color: const Color(0xFF161622),
                 borderRadius: BorderRadius.circular(16),
               ),
              child: ListTile(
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
                title: Text(song.title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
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
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF7A5AF8))),
      error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
    );
  }
}
