import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../services/audio_service.dart';
import '../providers/providers.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider).value;
    final audioPlayer = ref.watch(audioPlayerProvider);

    if (currentSong == null) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        // Navigate to full player later
      },
      child: Container(
        height: 64,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: currentSong.isLocal 
                ? QueryArtworkWidget(
                    id: int.parse(currentSong.id),
                    type: ArtworkType.AUDIO,
                    artworkWidth: 64,
                    artworkHeight: 64,
                    artworkBorder: BorderRadius.zero,
                    nullArtworkWidget: Container(
                      width: 64,
                      height: 64,
                      color: Colors.grey[800],
                      child: const Icon(LucideIcons.music, color: Colors.white54),
                    ),
                  )
                : Image.network(
                    currentSong.coverImage ?? 'https://via.placeholder.com/64',
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 64,
                      height: 64,
                      color: Colors.grey[800],
                      child: const Icon(LucideIcons.music, color: Colors.white54),
                    ),
                  ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          currentSong.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!currentSong.isLocal)
                        _OfflineBadge(songId: currentSong.id),
                    ],
                  ),
                  Text(
                    currentSong.artist,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Consumer(
              builder: (context, ref, child) {
                final likedSongs = ref.watch(likedSongsProvider).value ?? [];
                final isLiked = likedSongs.any((s) => s.id == currentSong.id);
                return IconButton(
                  icon: Icon(
                    isLiked ? Icons.favorite : Icons.favorite_border,
                    color: isLiked ? Colors.pinkAccent : Colors.white54,
                    size: 20,
                  ),
                  onPressed: () {
                    ref.read(likedSongsProvider.notifier).toggleLike(currentSong);
                  },
                );
              },
            ),
            StreamBuilder<bool>(
              stream: audioPlayer.playingStream,
              builder: (context, snapshot) {
                final isPlaying = snapshot.data ?? false;
                return IconButton(
                  icon: Icon(isPlaying ? LucideIcons.pause : LucideIcons.play),
                  color: Colors.white,
                  onPressed: () {
                    if (isPlaying) {
                      audioPlayer.pause();
                    } else {
                      audioPlayer.play();
                    }
                  },
                );
              },
            ),
            IconButton(
              icon: const Icon(LucideIcons.skipForward),
              color: Colors.white,
              onPressed: () {
                audioPlayer.seekToNext();
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _OfflineBadge extends ConsumerWidget {
  final String songId;
  const _OfflineBadge({required this.songId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCached = ref.watch(isSongCachedProvider(songId));
    return isCached.when(
      data: (cached) => cached
          ? const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(LucideIcons.arrowDownCircle, size: 14, color: Colors.greenAccent),
            )
          : const SizedBox.shrink(),
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
