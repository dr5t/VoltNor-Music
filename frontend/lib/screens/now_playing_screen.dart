import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_service.dart';
import '../services/download_service.dart';
import '../providers/providers.dart';
import '../models/song.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/lyrics_card.dart';
import 'queue_screen.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  String _formatDuration(Duration? duration) {
    if (duration == null) return "0:00";
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return "${duration.inHours}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider).value;
    final audioPlayer = ref.watch(audioPlayerProvider);
    final positionData = ref.watch(positionDataProvider).value;

    if (currentSong == null) {
      return const Scaffold(
        body: Center(child: Text("No song currently playing")),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronDown),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Now Playing',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1.5),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.moreVertical),
            onPressed: () {},
          )
        ],
      ),
      body: Stack(
        children: [
          // Background blurry image
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: currentSong.isLocal
                    ? const AssetImage('assets/placeholder.png') as ImageProvider // Replace with proper local fetch if needed
                    : NetworkImage(currentSong.coverImage ?? 'https://via.placeholder.com/500'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.8),
                  Colors.black,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Editorial Player Layout (Glassmorphic Card)
                  Hero(
                    tag: 'album_art_${currentSong.id}',
                    child: Container(
                      width: MediaQuery.of(context).size.width - 48,
                      height: MediaQuery.of(context).size.width - 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(48),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(48),
                        child: Stack(
                          children: [
                            // Blurry background inside card
                            Positioned.fill(
                              child: currentSong.isLocal
                                  ? Container(color: Colors.grey[900])
                                  : Image.network(
                                      currentSong.coverImage ?? 'https://via.placeholder.com/500',
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            Positioned.fill(
                              child: BackdropFilter(
                                filter: ColorFilter.mode(
                                  Colors.black.withOpacity(0.4),
                                  BlendMode.darken,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.white.withOpacity(0.1),
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.4),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.1),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Track Info Overlay (Editorial Style)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'NOW PLAYING',
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 4,
                                        color: Colors.white.withOpacity(0.5),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      currentSong.title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: 'Newsreader',
                                        fontSize: 48,
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        height: 1,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      currentSong.artist,
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: 1,
                                        color: const Color(0xFFD6EF46), // Lime accent
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Quality Badges
                            Positioned(
                              bottom: 24,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildBadge('24-BIT / 96KHZ'),
                                  const SizedBox(width: 8),
                                  _buildBadge('SPATIAL', isAccent: true),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Title and Artist
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    currentSong.title,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _CachingIndicator(song: currentSong),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              currentSong.artist,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withOpacity(0.7),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: ref.watch(likedSongsProvider).when(
                              data: (liked) => Icon(
                                liked.any((s) => s.id == currentSong.id) ? LucideIcons.heart : LucideIcons.heart,
                                color: liked.any((s) => s.id == currentSong.id) ? Colors.redAccent : Colors.white,
                                fill: liked.any((s) => s.id == currentSong.id) ? 1 : 0,
                              ),
                              loading: () => const Icon(LucideIcons.heart, color: Colors.white24),
                              error: (_, __) => const Icon(LucideIcons.heart, color: Colors.white),
                            ),
                        onPressed: () => ref.read(likedSongsProvider.notifier).toggleLike(currentSong),
                      ),
                      _DownloadButton(song: currentSong),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Progress Bar
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 4,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white.withOpacity(0.2),
                      thumbColor: Colors.white,
                    ),
                    child: Slider(
                      value: (positionData?.position.inMilliseconds.toDouble() ?? 0.0)
                          .clamp(0.0, positionData?.duration.inMilliseconds.toDouble() ?? 0.0),
                      max: positionData?.duration.inMilliseconds.toDouble() ?? 1.0,
                      onChanged: (value) {
                        audioPlayer.seek(Duration(milliseconds: value.round()));
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(positionData?.position),
                          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
                        ),
                        Text(
                          _formatDuration(positionData?.duration),
                          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Shuffle
                      ref.watch(shuffleModeProvider).when(
                            data: (enabled) => IconButton(
                              icon: Icon(
                                LucideIcons.shuffle,
                                size: 24,
                                color: enabled ? Colors.white : Colors.white.withOpacity(0.3),
                              ),
                              onPressed: () => ref.read(audioServiceProvider).setShuffleModeEnabled(!enabled),
                            ),
                            loading: () => const SizedBox(width: 48),
                            error: (_, __) => const SizedBox(width: 48),
                          ),
                      IconButton(
                        icon: const Icon(LucideIcons.skipBack, size: 36),
                        color: Colors.white,
                        onPressed: () => audioPlayer.seekToPrevious(),
                      ),
                      StreamBuilder<bool>(
                        stream: audioPlayer.playingStream,
                        builder: (context, snapshot) {
                          final isPlaying = snapshot.data ?? false;
                          return Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(
                                isPlaying ? LucideIcons.pause : LucideIcons.play,
                                size: 36,
                                color: Colors.black,
                              ),
                              onPressed: () {
                                if (isPlaying) {
                                  audioPlayer.pause();
                                } else {
                                  audioPlayer.play();
                                }
                              },
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.skipForward, size: 36),
                        color: Colors.white,
                        onPressed: () => audioPlayer.seekToNext(),
                      ),
                      // Repeat
                      ref.watch(loopModeProvider).when(
                            data: (mode) => IconButton(
                              icon: Icon(
                                mode == LoopMode.one
                                    ? LucideIcons.repeat1
                                    : LucideIcons.repeat,
                                size: 24,
                                color: mode == LoopMode.off ? Colors.white.withOpacity(0.3) : Colors.white,
                              ),
                              onPressed: () {
                                final nextMode = mode == LoopMode.off
                                    ? LoopMode.all
                                    : (mode == LoopMode.all ? LoopMode.one : LoopMode.off);
                                ref.read(audioServiceProvider).setLoopMode(nextMode);
                              },
                            ),
                            loading: () => const SizedBox(width: 48),
                            error: (_, __) => const SizedBox(width: 48),
                          ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Secondary Controls (Queue)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(LucideIcons.listMusic, size: 24),
                        color: Colors.white.withOpacity(0.7),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const QueueScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Lyrics Card
                  const LyricsCard(),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, {bool isAccent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isAccent ? const Color(0xFFD6EF46).withOpacity(0.2) : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: isAccent ? const Color(0xFFD6EF46).withOpacity(0.3) : Colors.white.withOpacity(0.1),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: isAccent ? const Color(0xFFD6EF46) : Colors.white.withOpacity(0.7),
        ),
      ),
    );
  }
}

class _DownloadButton extends ConsumerStatefulWidget {
  final Song song;
  const _DownloadButton({required this.song});

  @override
  ConsumerState<_DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends ConsumerState<_DownloadButton> {
  bool _downloading = false;

  @override
  Widget build(BuildContext context) {
    if (widget.song.isLocal) return const SizedBox.shrink();

    final isDownloaded = ref.watch(isSongDownloadedProvider(widget.song.id));

    return isDownloaded.when(
      data: (downloaded) {
        if (downloaded) {
          return const Icon(LucideIcons.checkCircle, color: Colors.greenAccent, size: 24);
        }
        if (_downloading) {
          return const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          );
        }
        return IconButton(
          icon: const Icon(LucideIcons.arrowDownCircle, size: 24),
          color: Colors.white,
          onPressed: () async {
            setState(() => _downloading = true);
            final downloadService = ref.read(downloadServiceProvider);
            await downloadService.downloadSong(widget.song);
            ref.invalidate(isSongDownloadedProvider(widget.song.id));
            ref.invalidate(downloadedSongsProvider);
            if (mounted) setState(() => _downloading = false);
          },
        );
      },
      loading: () => const SizedBox(width: 24, height: 24),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _CachingIndicator extends ConsumerWidget {
  final Song song;
  const _CachingIndicator({required this.song});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (song.isLocal) return const SizedBox.shrink();

    final isCaching = ref.watch(isSongCachingProvider(song.id)).value ?? false;
    final isCached = ref.watch(isSongCachedProvider(song.id)).value ?? false;

    if (isCaching) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: VoltAtelierColors.primary.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(strokeWidth: 2, color: VoltAtelierColors.primary),
            ),
            const SizedBox(width: 6),
            Text(
              'Caching',
              style: VoltAtelierTextStyles.bodySmallPrimary.copyWith(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    if (isCached) {
      return const Icon(LucideIcons.checkCircle, size: 14, color: Colors.greenAccent);
    }

    return const SizedBox.shrink();
  }
}
