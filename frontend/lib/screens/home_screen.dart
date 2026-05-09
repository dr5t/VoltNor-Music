import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../providers/providers.dart';
import '../services/audio_service.dart';
import '../services/local_audio_service.dart';
import '../services/download_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_to_playlist_sheet.dart';
import '../widgets/permission_dialog.dart';
import '../models/song.dart';
import 'admin_panel_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsyncValue = ref.watch(songsProvider);
    final audioService = ref.watch(audioServiceProvider);
    final localSongsAsync = ref.watch(localSongsProvider);
    final permissionAsync = ref.watch(permissionStateProvider);
    final localAudioService = ref.watch(localAudioServiceProvider);
    final authState = ref.watch(authStateProvider);
    final user = authState.asData?.value;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    // Helper to show permission dialog
    void requestLocalAccess() async {
      final isPermanent = await localAudioService.isPermanentlyDenied();
      
      if (isPermanent) {
        if (!context.mounted) return;
        showDialog(
          context: context,
          builder: (context) => PermissionDialog(
            isPermanent: true,
            onAllow: () {
              Navigator.pop(context);
              localAudioService.openSettings();
            },
            onDeny: () => Navigator.pop(context),
          ),
        );
        return;
      }

      final granted = await localAudioService.checkAndRequestPermissions();
      if (granted) {
        ref.invalidate(permissionStateProvider);
        ref.invalidate(localSongsProvider);
      }
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 80,
            floating: true,
            pinned: true,
            backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.8),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onLongPress: () {
                          final authAsync = ref.read(authStateProvider);
                          final user = authAsync.asData?.value;
                          if (user != null && user.isAdmin) {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Admin access only'), duration: Duration(seconds: 2)),
                            );
                          }
                        },
                        child: Row(
                          children: [
                            Icon(LucideIcons.music, color: theme.colorScheme.onSurface, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              'Volt.Atelier',
                              style: textTheme.titleLarge?.copyWith(
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 14,
                        backgroundImage: (user?.avatar != null && user!.avatar.isNotEmpty)
                            ? NetworkImage(user.avatar)
                            : const NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Hero Section
                Text(
                  'A sonic boutique,',
                  style: textTheme.displayMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Curated for you.',
                  style: textTheme.displayMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 40),
                
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      Icon(LucideIcons.search, size: 20, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 16),
                      Text(
                        'Search artists, tracks, moods...',
                        style: textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 48),

                // LATEST ARRIVALS
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LATEST ARRIVALS',
                          style: textTheme.labelSmall?.copyWith(
                            letterSpacing: 2,
                            color: theme.colorScheme.primaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Trending Now',
                          style: textTheme.headlineMedium,
                        ),
                      ],
                    ),
                    Text(
                      'See all',
                      style: textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        decoration: TextDecoration.underline,
                        decorationColor: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
          
          // Trending Now List
          songsAsyncValue.when(
            data: (songs) {
              if (songs.isEmpty) {
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: Center(
                      child: Text('No tracks available', style: textTheme.bodyLarge),
                    ),
                  ),
                );
              }
              return SliverToBoxAdapter(
                child: SizedBox(
                  height: 340,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      final song = songs[index];
                      return GestureDetector(
                        onTap: () => audioService.playQueue(songs, initialIndex: index),
                        child: Container(
                          width: 260,
                          margin: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: NetworkImage(song.coverImage ?? 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?auto=format&fit=crop&q=80&w=400'),
                              fit: BoxFit.cover,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              children: [
                                // Gradient for text readability
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          Colors.black.withValues(alpha: 0.9),
                                          Colors.black.withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Download button
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: _SongDownloadChip(song: song),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.surface.withValues(alpha: 0.8),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                                        ),
                                        child: Text(
                                          'NEW ARRIVAL',
                                          style: textTheme.labelSmall?.copyWith(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 2,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        song.title,
                                        style: textTheme.headlineSmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        song.artist,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: Colors.white70,
                                          fontStyle: FontStyle.italic,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: SizedBox(height: 340, child: Center(child: CircularProgressIndicator())),
            ),
            error: (e, st) => SliverToBoxAdapter(
              child: Center(child: Text('Error: $e')),
            ),
          ),

          // LOCAL VAULT SECTION
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LOCAL VAULT',
                            style: textTheme.labelSmall?.copyWith(
                              letterSpacing: 2,
                              color: VoltAtelierColors.primaryVariant,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your Device Library',
                            style: textTheme.headlineMedium,
                          ),
                        ],
                      ),
                      permissionAsync.when(
                        data: (granted) => granted 
                          ? IconButton(
                              icon: const Icon(LucideIcons.refreshCw, size: 18),
                              onPressed: () => ref.invalidate(localSongsProvider),
                            )
                          : const SizedBox.shrink(),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          permissionAsync.when(
            data: (granted) {
              if (!granted) {
                return SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: VoltAtelierColors.surfaceContainerHigh.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: VoltAtelierColors.primaryVariant.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      children: [
                        const Icon(LucideIcons.lock, size: 32, color: VoltAtelierColors.onSurfaceVariant),
                        const SizedBox(height: 16),
                        Text(
                          'Access Restricted',
                          style: VoltAtelierTextStyles.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Allow access to your local storage to play your own .mp3 and .wav files.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(color: VoltAtelierColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => PermissionDialog(
                                onAllow: () {
                                  Navigator.pop(context);
                                  requestLocalAccess();
                                },
                                onDeny: () => Navigator.pop(context),
                              ),
                            );
                          },
                          child: const Text('Grant Access'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return localSongsAsync.when(
                data: (localSongs) {
                  if (localSongs.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Center(
                          child: Text(
                            'No .mp3 or .wav files found on device.',
                            style: textTheme.bodyLarge?.copyWith(color: VoltAtelierColors.onSurfaceVariant),
                          ),
                        ),
                      ),
                    );
                  }
                  
                  // Wrap local SongModel into our Song class
                  final wrappedSongs = localSongs.map((s) => Song.fromSongModel(s)).toList();

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final song = wrappedSongs[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainer.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.1)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: QueryArtworkWidget(
                                id: localSongs[index].id,
                                type: ArtworkType.AUDIO,
                                artworkWidth: 48,
                                artworkHeight: 48,
                                artworkBorder: BorderRadius.zero,
                                nullArtworkWidget: Container(
                                  width: 48,
                                  height: 48,
                                  color: VoltAtelierColors.primaryContainer.withValues(alpha: 0.1),
                                  child: const Icon(LucideIcons.music, color: VoltAtelierColors.primaryContainer),
                                ),
                              ),
                            ),
                            title: Text(
                              song.title,
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              song.artist,
                              style: textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                            ),
                            trailing: IconButton(
                              icon: const Icon(LucideIcons.playCircle, color: VoltAtelierColors.primaryContainer),
                              onPressed: () => audioService.playQueue(wrappedSongs, initialIndex: index),
                            ),
                          ),
                        );
                      },
                      childCount: wrappedSongs.length,
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: Center(child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  )),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Center(child: Text('Error loading local music: $e')),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
            error: (e, _) => SliverToBoxAdapter(child: Center(child: Text('Permission Error: $e'))),
          ),
          
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Browse All Header
                Text(
                  'The Collections',
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore the sonic spectrum by category',
                  style: textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                
                // Categories
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildCategoryCard(
                      context,
                      'Ambient',
                      VoltAtelierColors.surfaceContainerHigh,
                      LucideIcons.wind,
                    ),
                    _buildCategoryCard(
                      context,
                      'Rhythm',
                      VoltAtelierColors.surfaceContainerHigh,
                      LucideIcons.mic2,
                    ),
                    _buildCategoryCard(
                      context,
                      'Orchestral',
                      VoltAtelierColors.surfaceContainerHigh,
                      LucideIcons.music4,
                    ),
                    _buildCategoryCard(
                      context,
                      'Acoustic',
                      VoltAtelierColors.surfaceContainerHigh,
                      LucideIcons.music,
                      accentColor: theme.colorScheme.primaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                
                // Personalized Radio
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                  ),
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BASED ON YOUR PREFERENCES',
                        style: textTheme.labelSmall?.copyWith(
                          letterSpacing: 2,
                          color: theme.colorScheme.primaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Atelier Radio',
                        style: textTheme.headlineMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Stations generated from the artists you love. No repeats, no fillers. Just pure curated flow tailored to your current vibration.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(LucideIcons.play, size: 18),
                          label: const Text('START LISTENING'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            textStyle: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 120), // Bottom padding for player
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, String title, Color bgColor, IconData icon, {Color? accentColor}) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2)),
      ),
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -12,
            child: Icon(
              icon,
              size: 64,
              color: (accentColor ?? Colors.white).withValues(alpha: 0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                size: 24,
                color: accentColor ?? theme.colorScheme.onSurfaceVariant,
              ),
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SongDownloadChip extends ConsumerStatefulWidget {
  final Song song;
  const _SongDownloadChip({required this.song});

  @override
  ConsumerState<_SongDownloadChip> createState() => _SongDownloadChipState();
}

class _SongDownloadChipState extends ConsumerState<_SongDownloadChip> {
  bool _downloading = false;

  @override
  Widget build(BuildContext context) {
    final isDownloaded = ref.watch(isSongDownloadedProvider(widget.song.id));
    return isDownloaded.when(
      data: (downloaded) {
        if (downloaded) {
          return Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(LucideIcons.checkCircle, size: 18, color: Colors.greenAccent),
          );
        }
        if (_downloading) {
          return Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
          );
        }
        return GestureDetector(
          onTap: () async {
            setState(() => _downloading = true);
            final downloadService = ref.read(downloadServiceProvider);
            await downloadService.downloadSong(widget.song);
            ref.invalidate(isSongDownloadedProvider(widget.song.id));
            ref.invalidate(downloadedSongsProvider);
            if (mounted) setState(() => _downloading = false);
          },
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(LucideIcons.arrowDownCircle, size: 18, color: Colors.white70),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
