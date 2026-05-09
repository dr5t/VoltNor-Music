import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/providers.dart';
import '../services/audio_service.dart';
import '../services/download_service.dart';
import '../models/song.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/song_row.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: VoltAtelierColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsets.only(left: 24.0, top: 8, bottom: 8),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: VoltAtelierColors.primary.withOpacity(0.3), width: 1.5),
            ),
            padding: const EdgeInsets.all(2),
            child: CircleAvatar(
              backgroundImage: const NetworkImage(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuBsrxK-5EH4fS-tf-35w7jgjvzvhy45sY6BLDmM1iE5k3r4LBR8cKoo4fg08Bb8ktZXPmX-befmyVvtRT_QpPwgq_BDQ5sxDC_G-cvZxdd9kKCIqNiwW1DTAKU_2e-BhLX9oJmL5DUjO0vV6FSK3plL7vmQQWF17QBAsi7kTFTP8edKNfx9m5jzIuY60Ru3M3mAaE-O4AkPh883FsXtaPkH7vRaaL5Lr8QJOQUPWATPcl7dUCe0EY_a2-idOPnGVc1V0P9jcHDirMNC',
              ),
            ),
          ),
        ),
        title: Text(
          'Library',
          style: VoltAtelierTextStyles.brandTitleMedium,
        ),
        actions: [
          IconButton(
            padding: const EdgeInsets.only(right: 20.0),
            icon: const Icon(LucideIcons.search, color: VoltAtelierColors.onSurface, size: 22),
            onPressed: () {},
          ),
          IconButton(
            padding: const EdgeInsets.only(right: 24.0),
            icon: const Icon(LucideIcons.plus, color: VoltAtelierColors.onSurface, size: 22),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            _buildLikedSongsShortcut(context, ref),
            const SizedBox(height: 32),
            _RecentlyPlayedSection(),
            const SizedBox(height: 40),
            _buildPlaylistsSection(context),
            const SizedBox(height: 40),
            _buildYourArtistsSection(context),
            const SizedBox(height: 40),
            _DownloadsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildLikedSongsShortcut(BuildContext context, WidgetRef ref) {
    final likedSongsCount = ref.watch(likedSongsProvider).value?.length ?? 0;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: GestureDetector(
        onTap: () {
          final songs = ref.read(likedSongsProvider).value;
          if (songs != null && songs.isNotEmpty) {
             ref.read(audioServiceProvider).playQueue(songs);
          }
        },
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF6366F1),
                const Color(0xFFA855F7),
                const Color(0xFFEC4899),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.pink.withOpacity(0.2),
                blurRadius: 24,
                offset: const Offset(0, 12),
              )
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -20,
                child: Icon(
                  Icons.favorite,
                  size: 140,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Liked Songs',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.w900,
                        fontSize: 26,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$likedSongsCount songs',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 24,
                top: 0,
                bottom: 0,
                child: Center(
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 26,
                    child: Icon(LucideIcons.play, color: Color(0xFFEC4899), size: 24),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaylistsSection(BuildContext context) {
    final playlists = [
      {
        'title': 'After Hours Mix',
        'subtitle': '48 Tracks • Curated for You',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD_fDjkwts7DsWfbOS5R5PjM1XmMyl-0E7Z0_eGqDOlPXp8jlvWpFg_CsIZyg7uPDrZLPzl2DvgQeHBgZWVsMZTuJLzdkiwdP39tn4AtaAcBGU4HH6geAvlFrji7QkZUrn1gG33nXni6_iorsttKa_X8-7OFbDMaeNC-OKm7k7Mfc5rd3BbNXkoap_njb5IpL7dfbDr722bEmnV5zvxtKWcgoDBmttfkLbBHnfwsVIpUtvqnJrxkYjb8g6EpruIrK40-qToL3k6KIy2'
      },
      {
        'title': 'Late Night Jazz',
        'subtitle': '120 Tracks • Essential Cuts',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBWxnj7CSvAvK_BJo8AZX_yiSaco_rgTSuykPY-oSHB_mTZQ5QEsz_SKF33UukrGTSCDbmwdL2_yhhfUbddsLVrnzdMGysJ8ieX0zQe8jAj3cmn2xikaUIIuxpb54Z8Q3vNgsoBfd4HKRHR2vtansEe_cD1wreTN7F_hiLpWYjHJESFFVQjG9cxEuMbVfBJc-vTrYzKxQpnTka1gylwJnvzGpkt8-6JpJUDXmtCRyb9rYpmb4ZFwUAI5o3Iri8mFjl9Se0JPG-Xai4f'
      },
      {
        'title': 'Rainy Day Beats',
        'subtitle': '32 Tracks • Chill Focus',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDuKPSnObqQncTVFPi9AzehBKnGbNem5IU1yvxVZb7CZmSR60fWzAHDBrPwFcvWaEB21qpKzrbyiXXXA2lctoEqCfBcSyjbN0CoZgjjtmKwVL27UcYiQLyUhKm4EhfrlDvK5BKFFjV_HJ31cQQhf1UUv2EhnuIxHR8_G3eyteBME3CSFpotWkCYOursL3PLKJmw4TjIooX0Trb_QK6DII2-b4WRhXdqpqVdh-XMe225KGhC9wEgnbs8qiIIcgUtuIUv0kLrvpxdXQN_'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Playlists',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              Text(
                'VIEW ALL',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 280,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            scrollDirection: Axis.horizontal,
            itemCount: playlists.length,
            separatorBuilder: (context, index) => const SizedBox(width: 24),
            itemBuilder: (context, index) {
              final playlist = playlists[index];
              return _buildPlaylistCard(
                title: playlist['title']!,
                subtitle: playlist['subtitle']!,
                imageUrl: playlist['image']!,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlaylistCard({required String title, required String subtitle, required String imageUrl}) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFF262626),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            imageUrl,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black,
                  Colors.black54,
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white10)),
                color: Colors.white10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFFADAAAA),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYourArtistsSection(BuildContext context) {
    final artists = [
      {
        'name': 'Travis Scott',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBmwXcz_UF3KHr5mhHMNPuezzZsAYptAtPLiFz-GQ_CviC2xsVb8ksABrlqV1I8AwyZvoYfzZuV9vabtiEGC1vQZARh-L2paD2frwaX7KmulUmh6xtXDi6hm1N4yrPzRFEtd5-NqpSHC30uUatPOj3zzE4YDuqIzxMYrv4RU-OS6bkxK83ysvYadP9_dMC4hRd1MnS6HIPYzGO3Bwy4bJpJAfDPp_omWllicJ8BMSXM3TWsJmwb3a4aAqsIeXvO0DO1xZox1jFSOsJY'
      },
      {
        'name': '21 Savage',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCYojEp60ZJfXWDyCZVsjj9bQ071q4QPvAnU39LbzlqnxKjokxq-bieghgq4mkbL2d2-nYgQZqsd6D161v0FHk46O-nQQdBT78GuY7DHJyZxZ3pfNNYvMMCF9fYM8Kv6PGqxzU-oJ1xmpAedT0_v6s2PGhcYHyFPe38U0pyO1hbPfRMw7k1PiYzXwaXqjLdLm5IZzzcFrYchQiE8whxppoXsjqrStu_4kIAXQlRKPQLTPtgYC8ZSYYHNmhy1pJl4lOtPpPKGtNZ8JOx'
      },
      {
        'name': 'Metro Boomin',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBO1Q4qqQ6siBm2mY97MtX8nooIUsl6OgHjE5tKlArMLOeNve07wqEby4RMknI_pPmbN9KVBjNPhdh_c9UTcFScPQRyp9pHIbaDrJjNEtabDr5rffk9n6wLzaeo9qBgDRAgCfVSa75f6_73KpGGbjoXbCz_FnA4wysHMGNRepTnO8ZYynTPpi7yUC7EvfqgJWPXXQIqdX8otbVpuu5Ol_vCkvW58hJ9R8M7EgYd8Ak1AiuZSrJKXCYAuBo8PV0pHYGtAgGgUCRIiBTS'
      },
      {
        'name': 'Gunna',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDx9RzVXJfPBb7LQjP0sY8sptmFIdAVMbzary4YkI84DukzP4AmtKIHBfFlq36Tg_JuL9MwmxpbJuhETgjaLCT2UFQU7YYMmhCPCmpFzSGKAlXSd2yvipYkywotL1Jndao9HecXWdELpDxlvccoy5Lh-zPzgTWHh8hl-MBLDhT3K50ikqtPzPzPxzDGhF0sgFlm83SDwrXAZwN3k_a-o5o8HfnIvh7R_50GMaxtqLvnYnZBknQ1cd-SZNy52XjRuwAI4b4fUwKdCdin'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            'Your Artists',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.w800,
              fontSize: 24,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            scrollDirection: Axis.horizontal,
            itemCount: artists.length,
            separatorBuilder: (context, index) => const SizedBox(width: 32),
            itemBuilder: (context, index) {
              final artist = artists[index];
              return _buildArtistAvatar(
                name: artist['name']!,
                imageUrl: artist['image']!,
                context: context
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildArtistAvatar({required String name, required String imageUrl, required BuildContext context}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              width: 2,
            ),
          ),
          padding: const EdgeInsets.all(4),
          child: CircleAvatar(
            backgroundImage: NetworkImage(imageUrl),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

/// Downloads section that uses real data from the DownloadService.
class _DownloadsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadedSongs = ref.watch(downloadedSongsProvider);
    final audioService = ref.watch(audioServiceProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.arrowDownCircle, size: 22, color: Colors.greenAccent),
                  const SizedBox(width: 10),
                  const Text(
                    'Downloads',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
              downloadedSongs.when(
                data: (songs) => Text(
                  '${songs.length} songs',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          downloadedSongs.when(
            data: (songs) {
              if (songs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      Icon(LucideIcons.download, size: 40, color: Colors.white.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text(
                        'No downloads yet',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap the download icon on any song\nto save it for offline listening.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: songs.asMap().entries.map((entry) {
                  final index = entry.key;
                  final song = entry.value;
                  return _DownloadedSongTile(
                    song: song,
                    onPlay: () => audioService.playQueue(songs, initialIndex: index),
                    onDelete: () async {
                      final downloadService = ref.read(downloadServiceProvider);
                      await downloadService.deleteDownload(song.id);
                      ref.invalidate(downloadedSongsProvider);
                    },
                  );
                }).toList(),
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ],
      ),
    );
  }
}

class _DownloadedSongTile extends StatelessWidget {
  final Song song;
  final VoidCallback onPlay;
  final VoidCallback onDelete;

  const _DownloadedSongTile({
    required this.song,
    required this.onPlay,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GestureDetector(
        onTap: onPlay,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: song.coverImage != null
                    ? Image.network(
                        song.coverImage!,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholderArt(),
                      )
                    : _placeholderArt(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      song.artist,
                      style: const TextStyle(
                        color: Color(0xFFADAAAA),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.download_done, color: Colors.greenAccent, size: 20),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Color(0xFFADAAAA), size: 20),
                onSelected: (value) {
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(LucideIcons.trash2, size: 16, color: Colors.redAccent),
                        SizedBox(width: 8),
                        Text('Remove Download'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderArt() {
    return Container(
      width: 52,
      height: 52,
      color: const Color(0xFF262626),
      child: const Icon(LucideIcons.music, color: Colors.white54, size: 24),
    );
  }
}

class _RecentlyPlayedSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentlyPlayed = ref.watch(recentlyPlayedProvider);
    final audioService = ref.watch(audioServiceProvider);

    return recentlyPlayed.when(
      data: (songs) {
        if (songs.isEmpty) return const SizedBox.shrink();
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Recently Played',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                scrollDirection: Axis.horizontal,
                itemCount: songs.length,
                separatorBuilder: (context, index) => const SizedBox(width: 20),
                itemBuilder: (context, index) {
                  final song = songs[index];
                  return _RecentlyPlayedCard(
                    song: song,
                    onTap: () => audioService.playQueue(songs, initialIndex: index),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
    );
  }
}

class _RecentlyPlayedCard extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const _RecentlyPlayedCard({required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: song.coverImage != null && song.coverImage!.isNotEmpty
                  ? Image.network(
                      song.coverImage!,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholderArt(),
                    )
                  : _placeholderArt(),
            ),
            const SizedBox(height: 8),
            Text(
              song.title,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              song.artist,
              style: const TextStyle(
                color: Color(0xFFADAAAA),
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderArt() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF262626),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(LucideIcons.music, color: Colors.white24, size: 40),
    );
  }
}
