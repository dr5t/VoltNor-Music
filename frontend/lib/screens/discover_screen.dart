import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        title: const Text('Discover', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(LucideIcons.bell), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFeaturedCarousel(context),
            const SizedBox(height: 32),
            _buildSection(context, title: 'Made For You (Recommendations)', items: _getMockRecommendations()),
            const SizedBox(height: 32),
            _buildSection(context, title: 'New Releases', items: _getMockNewReleases()),
            const SizedBox(height: 100), // padding for player
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedCarousel(BuildContext context) {
    return SizedBox(
      height: 200,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.9),
        itemCount: 3,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              image: DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1493225457124-a1a2a5f5cb46?w=800&q=80'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
              padding: const EdgeInsets.all(24),
              alignment: Alignment.bottomLeft,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEW SINGLE', style: TextStyle(color: Color(0xFFF94B9F), fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('Midnight Vibes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
                  Text('The Weeknd', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required List<Map<String, String>> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF7A5AF8)),
                child: const Text('See All'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                width: 130,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 130,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        image: DecorationImage(
                          image: NetworkImage(item['image']!),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['title']!,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      item['subtitle']!,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Map<String, String>> _getMockRecommendations() {
    return [
      {'title': 'Discover Weekly', 'subtitle': 'New music for you', 'image': 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=500&q=80'},
      {'title': 'Daily Mix 1', 'subtitle': 'Pop, Dance', 'image': 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=500&q=80'},
      {'title': 'Release Radar', 'subtitle': 'Catch up on latest', 'image': 'https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=500&q=80'},
    ];
  }

  List<Map<String, String>> _getMockNewReleases() {
    return [
      {'title': 'Future Nostalgia', 'subtitle': 'Dua Lipa', 'image': 'https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?w=500&q=80'},
      {'title': 'After Hours', 'subtitle': 'The Weeknd', 'image': 'https://images.unsplash.com/photo-1493225457124-a1a2a5f5cb46?w=500&q=80'},
      {'title': 'Dawn FM', 'subtitle': 'The Weeknd', 'image': 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=500&q=80'},
    ];
  }
}
