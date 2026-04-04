import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0F),
        appBar: AppBar(
          title: const Text('Your Library', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(icon: const Icon(LucideIcons.plus), onPressed: () {}),
          ],
          bottom: TabBar(
            isScrollable: true,
            labelColor: const Color(0xFF7A5AF8),
            unselectedLabelColor: Colors.white54,
            indicatorColor: const Color(0xFF7A5AF8),
            tabs: const [
              Tab(text: 'Playlists'),
              Tab(text: 'Albums'),
              Tab(text: 'Artists'),
              Tab(text: 'Downloaded'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildPlaylistsTab(),
            _buildEmptyState('Albums'),
            _buildEmptyState('Artists'),
            _buildEmptyState('Downloaded'),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistsTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        if (index == 0) {
          // Liked Songs Special Tile
          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF7A5AF8), Color(0xFFF94B9F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(16),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(LucideIcons.heart, color: Colors.white, size: 32),
                SizedBox(height: 16),
                Text('Liked Songs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                Text('128 songs', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          );
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage('https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=500&q=80&fit=crop'),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('Chill Mix $index', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('Created by You', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(String type) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.music2, size: 80, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text(
            'No $type Yet',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Your saved $type will appear here',
            style: TextStyle(color: Colors.white.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }
}
