import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../models/song.dart';

class AdminPanelScreen extends ConsumerStatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  ConsumerState<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends ConsumerState<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Single song form controllers
  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  final _urlController = TextEditingController();
  final _coverController = TextEditingController();
  final _albumController = TextEditingController();
  final _genreController = TextEditingController();
  final _durationController = TextEditingController();

  final _bulkController = TextEditingController();
  final _bulkArtistController = TextEditingController();
  final _bulkGenreController = TextEditingController();
  final _bulkCoverController = TextEditingController();
  final _promoteEmailController = TextEditingController();
  final _librarySearchController = TextEditingController();

  List<Map<String, dynamic>> _pendingImports = [];
  List<Song> _librarySearchResults = [];
  bool _isAdding = false;
  bool _isBulkImporting = false;
  bool _isSearchingLibrary = false;
  String? _statusMessage;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadStats();
    _searchLibrary(''); // Initial load
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _artistController.dispose();
    _urlController.dispose();
    _coverController.dispose();
    _albumController.dispose();
    _genreController.dispose();
    _durationController.dispose();
    _bulkController.dispose();
    _bulkArtistController.dispose();
    _bulkGenreController.dispose();
    _bulkCoverController.dispose();
    _promoteEmailController.dispose();
    _librarySearchController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    try {
      final api = ref.read(apiServiceProvider);
      final stats = await api.fetchStats();
      if (mounted) setState(() => _stats = stats);
    } catch (e) {
      // Stats loading is non-critical
    }
  }

  Future<void> _searchLibrary(String query) async {
    if (mounted) setState(() => _isSearchingLibrary = true);
    try {
      final api = ref.read(apiServiceProvider);
      List<Song> results;
      if (query.trim().isEmpty) {
        results = await api.fetchSongs();
      } else {
        results = await api.searchSongs(query);
      }
      if (mounted) {
        setState(() {
          _librarySearchResults = results;
          _isSearchingLibrary = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isSearchingLibrary = false);
    }
  }

  Future<void> _promoteUser() async {
    final email = _promoteEmailController.text.trim();
    if (email.isEmpty) {
      _showStatus('❌ Please enter an email.', isError: true);
      return;
    }

    setState(() => _isAdding = true);
    try {
      final api = ref.read(apiServiceProvider);
      await api.promoteUser(email);
      _showStatus('✅ User "$email" promoted to admin.');
      _promoteEmailController.clear();
    } catch (e) {
      _showStatus('❌ Promotion failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  Future<void> _addSingle() async {
    final title = _titleController.text.trim();
    final artist = _artistController.text.trim();
    final url = _urlController.text.trim();

    if (title.isEmpty || artist.isEmpty || url.isEmpty) {
      _showStatus('❌ Title, Artist, and MP3 URL are required.', isError: true);
      return;
    }

    setState(() => _isAdding = true);
    try {
      final api = ref.read(apiServiceProvider);
      await api.addSong(
        title: title,
        artist: artist,
        fileUrl: url,
        coverImage: _coverController.text.trim().isNotEmpty ? _coverController.text.trim() : null,
        album: _albumController.text.trim().isNotEmpty ? _albumController.text.trim() : null,
        genre: _genreController.text.trim().isNotEmpty ? _genreController.text.trim() : null,
        duration: int.tryParse(_durationController.text.trim()),
      );
      _showStatus('✅ "$title" added successfully!');
      _titleController.clear();
      _artistController.clear();
      _urlController.clear();
      _coverController.clear();
      _albumController.clear();
      _genreController.clear();
      _durationController.clear();
      ref.invalidate(songsProvider);
      _loadStats();
    } catch (e) {
      _showStatus('❌ Failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  Future<void> _bulkImport() async {
    final text = _bulkController.text.trim();
    if (text.isEmpty) {
      _showStatus('❌ Paste a JSON array of songs.', isError: true);
      return;
    }

    List<dynamic> parsed;
    try {
      parsed = jsonDecode(text);
    } catch (e) {
      _showStatus('❌ Invalid JSON. Must be an array of objects.', isError: true);
      return;
    }

    setState(() => _isBulkImporting = true);
    try {
      final api = ref.read(apiServiceProvider);
      final songs = parsed.map((e) => Map<String, dynamic>.from(e)).toList();
      final result = await api.addSongsBulk(songs);
      final added = result['added'] ?? 0;
      final errors = result['errors'] ?? 0;
      final total = result['total'] ?? '?';
      _showStatus('✅ Added $added songs ($errors errors). Total: $total');
      _bulkController.clear();
      ref.invalidate(songsProvider);
      _loadStats();
    } catch (e) {
      _showStatus('❌ Bulk import failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isBulkImporting = false);
    }
  }

  void _showStatus(String msg, {bool isError = false}) {
    if (mounted) setState(() => _statusMessage = msg);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _statusMessage = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.asData?.value;

    if (user == null || !user.isAdmin) {
      return _buildRestrictedAccess(context);
    }

    return Scaffold(
      backgroundColor: VoltAtelierColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: VoltAtelierColors.background.withValues(alpha: 0.8),
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Studio Control', style: VoltAtelierTextStyles.brandTitleMedium),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 64, bottom: 16),
            ),
            leading: IconButton(
              icon: const Icon(LucideIcons.arrowLeft, color: VoltAtelierColors.onSurface),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                onPressed: _loadStats,
                icon: const Icon(LucideIcons.refreshCw, size: 20, color: VoltAtelierColors.primary),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Stats Dashboard
                if (_stats != null) _buildStatsDashboard(),
                
                // Status message
                if (_statusMessage != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: _statusMessage!.startsWith('❌')
                          ? Colors.redAccent.withValues(alpha: 0.1)
                          : VoltAtelierColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _statusMessage!.startsWith('❌') 
                            ? Colors.redAccent.withValues(alpha: 0.3)
                            : VoltAtelierColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _statusMessage!.startsWith('❌') ? LucideIcons.alertCircle : LucideIcons.checkCircle2,
                          size: 16,
                          color: _statusMessage!.startsWith('❌') ? Colors.redAccent : VoltAtelierColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _statusMessage!,
                            style: VoltAtelierTextStyles.bodySmall.copyWith(
                              color: _statusMessage!.startsWith('❌') ? Colors.redAccent : VoltAtelierColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Tab Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: VoltAtelierColors.primary,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelColor: VoltAtelierColors.primary,
                    unselectedLabelColor: VoltAtelierColors.onSurfaceVariant,
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: 'Library'),
                      Tab(text: 'Single Track'),
                      Tab(text: 'Studio Import'),
                      Tab(text: 'User Access'),
                    ],
                  ),
                ),
                
                SizedBox(
                  height: MediaQuery.of(context).size.height - 250,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLibraryTab(),
                      _buildSingleTab(),
                      _buildBulkTab(),
                      _buildUserTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestrictedAccess(BuildContext context) {
    return Scaffold(
      backgroundColor: VoltAtelierColors.background,
      body: Stack(
        children: [
          // Background Effects
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: VoltAtelierColors.background),
                Opacity(
                  opacity: 0.2,
                  child: Image.network(
                    'https://images.unsplash.com/photo-1514525253344-f203857ca0ce?auto=format&fit=crop&q=80&w=1000',
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        VoltAtelierColors.background.withValues(alpha: 0.8),
                        VoltAtelierColors.background,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.redAccent.withValues(alpha: 0.2), width: 2),
                    ),
                    child: const Icon(LucideIcons.shieldAlert, size: 48, color: Colors.redAccent),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Verification Required',
                    style: VoltAtelierTextStyles.brandTitleMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Studio Control is only accessible to verified curators. This section allows managing the global sonic library.',
                    textAlign: TextAlign.center,
                    style: VoltAtelierTextStyles.bodyLarge,
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VoltAtelierColors.onSurface,
                        foregroundColor: VoltAtelierColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: const Text('Sign in as Admin'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: Text('Return to Player', style: VoltAtelierTextStyles.bodySmallPrimary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsDashboard() {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            VoltAtelierColors.primary.withValues(alpha: 0.15),
            VoltAtelierColors.primaryVariant.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: VoltAtelierColors.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(LucideIcons.music, _stats!['total']?.toString() ?? '0', 'Tracks'),
          _statItem(LucideIcons.users, _stats!['artistCount']?.toString() ?? '0', 'Artists'),
          _statItem(LucideIcons.library, (_stats!['genres'] as List?)?.length.toString() ?? '0', 'Genres'),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: VoltAtelierColors.primary),
        const SizedBox(height: 8),
        Text(value, style: VoltAtelierTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: VoltAtelierTextStyles.bodySmall.copyWith(fontSize: 10, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildLibraryTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: TextField(
            controller: _librarySearchController,
            onChanged: (val) => _searchLibrary(val),
            style: VoltAtelierTextStyles.input,
            decoration: InputDecoration(
              hintText: 'Search title, artist, or genre...',
              hintStyle: VoltAtelierTextStyles.inputHint,
              prefixIcon: const Icon(LucideIcons.search, size: 20, color: VoltAtelierColors.primary),
              suffixIcon: _librarySearchController.text.isNotEmpty 
                ? IconButton(
                    icon: const Icon(LucideIcons.x, size: 16),
                    onPressed: () {
                      _librarySearchController.clear();
                      _searchLibrary('');
                    },
                  )
                : (_isSearchingLibrary 
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : null),
              filled: true,
              fillColor: VoltAtelierColors.background.withValues(alpha: 0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: VoltAtelierColors.outlineVariant, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: VoltAtelierColors.outlineVariant, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: VoltAtelierColors.primary, width: 1.5),
              ),
            ),
          ),
        ),
        Expanded(
          child: _librarySearchResults.isEmpty && !_isSearchingLibrary
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.music, size: 48, color: VoltAtelierColors.onSurfaceVariant.withValues(alpha: 0.2)),
                      const SizedBox(height: 16),
                      Text('No tracks found matching your query.', style: VoltAtelierTextStyles.bodySmall),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
                  itemCount: _librarySearchResults.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final song = _librarySearchResults[index];
                    return _buildLibrarySongItem(song);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLibrarySongItem(Song song) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              song.coverImage ?? '',
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 48,
                height: 48,
                color: VoltAtelierColors.surfaceContainer,
                child: const Icon(LucideIcons.music, size: 24, color: VoltAtelierColors.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(song.title, style: VoltAtelierTextStyles.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(song.artist, style: VoltAtelierTextStyles.cardSubtitle),
                    const SizedBox(width: 8),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: const BoxDecoration(color: VoltAtelierColors.onSurfaceVariant, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(song.genre ?? 'General', style: VoltAtelierTextStyles.bodySmall.copyWith(color: VoltAtelierColors.primary, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: VoltAtelierColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              song.id.length > 4 ? song.id.substring(song.id.length - 4).toUpperCase() : song.id.toUpperCase(),
              style: VoltAtelierTextStyles.bodySmall.copyWith(fontFamily: 'monospace', fontSize: 9, color: VoltAtelierColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(LucideIcons.edit2, size: 18, color: VoltAtelierColors.primary),
                onPressed: () => _editSong(song),
              ),
              IconButton(
                icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.redAccent),
                onPressed: () => _confirmDelete(song),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _editSong(Song song) {
    final titleC = TextEditingController(text: song.title);
    final artistC = TextEditingController(text: song.artist);
    final urlC = TextEditingController(text: song.fileUrl);
    final coverC = TextEditingController(text: song.coverImage);
    final albumC = TextEditingController(text: song.album);
    final genreC = TextEditingController(text: song.genre);
    final durationC = TextEditingController(text: song.duration?.toString() ?? '');

    bool isUpdating = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: GlassContainer(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Edit Track', style: VoltAtelierTextStyles.titleLarge),
                      IconButton(
                        icon: const Icon(LucideIcons.x, color: VoltAtelierColors.onSurfaceVariant, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _field(titleC, 'Song Title', LucideIcons.music),
                  _field(artistC, 'Artist', LucideIcons.user),
                  _field(urlC, 'MP3 URL', LucideIcons.link, keyboard: TextInputType.url),
                  _field(coverC, 'Cover Image URL', LucideIcons.image),
                  _field(albumC, 'Album', LucideIcons.disc),
                  Row(
                    children: [
                      Expanded(child: _field(genreC, 'Genre', LucideIcons.tag)),
                      const SizedBox(width: 12),
                      Expanded(child: _field(durationC, 'Duration (sec)', LucideIcons.clock, keyboard: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isUpdating ? null : () async {
                        setDialogState(() => isUpdating = true);
                        try {
                          final api = ref.read(apiServiceProvider);
                          await api.updateSong(song.id, {
                            'title': titleC.text,
                            'artist': artistC.text,
                            'file_url': urlC.text,
                            'cover_image': coverC.text,
                            'album': albumC.text,
                            'genre': genreC.text,
                            'duration': int.tryParse(durationC.text),
                          });
                          if (context.mounted) Navigator.pop(context);
                          _showStatus('✅ Updated "${titleC.text}"');
                          ref.invalidate(songsProvider);
                          _searchLibrary(_librarySearchController.text);
                        } catch (e) {
                          if (context.mounted) setDialogState(() => isUpdating = false);
                          _showStatus('❌ Update failed: $e', isError: true);
                        }
                      },
                      child: isUpdating
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                          : const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSingleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Manual Input', style: VoltAtelierTextStyles.titleLarge),
          const SizedBox(height: 4),
          Text('Precisely add a single track to the library.', style: VoltAtelierTextStyles.bodySmall),
          const SizedBox(height: 24),
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _field(_titleController, 'Song Title *', LucideIcons.music),
                _field(_artistController, 'Artist *', LucideIcons.user),
                _field(_urlController, 'MP3 URL *', LucideIcons.link, keyboard: TextInputType.url),
                _field(_coverController, 'Cover Image URL', LucideIcons.image),
                _field(_albumController, 'Album', LucideIcons.disc),
                Row(
                  children: [
                    Expanded(child: _field(_genreController, 'Genre', LucideIcons.tag)),
                    const SizedBox(width: 12),
                    Expanded(child: _field(_durationController, 'Duration (sec)', LucideIcons.clock, keyboard: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isAdding ? null : _addSingle,
                    child: _isAdding
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                        : const Text('Add Track'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          _buildRecentUploadsSection(),
        ],
      ),
    );
  }

  Widget _buildRecentUploadsSection() {
    final songsAsync = ref.watch(songsProvider);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recently Curated', style: VoltAtelierTextStyles.titleLarge),
            TextButton(
              onPressed: () => ref.invalidate(songsProvider),
              child: Text('Refresh', style: VoltAtelierTextStyles.bodySmallPrimary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        songsAsync.when(
          data: (songs) {
            final recent = songs.take(5).toList();
            if (recent.isEmpty) {
              return Text('No tracks uploaded yet.', style: VoltAtelierTextStyles.bodySmall);
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recent.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final song = recent[index];
                return GlassContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          song.coverImage ?? '',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 44,
                            height: 44,
                            color: VoltAtelierColors.surfaceContainer,
                            child: const Icon(LucideIcons.music, size: 20, color: VoltAtelierColors.onSurfaceVariant),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(song.title, style: VoltAtelierTextStyles.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(song.artist, style: VoltAtelierTextStyles.cardSubtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.redAccent),
                        onPressed: () => _confirmDelete(song),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error loading tracks: $e', style: VoltAtelierTextStyles.bodySmall),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(Song song) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: VoltAtelierColors.surfaceContainer,
        title: Text('Delete Track', style: VoltAtelierTextStyles.titleLarge),
        content: Text('Are you sure you want to delete "${song.title}"?', style: VoltAtelierTextStyles.bodyLarge),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: VoltAtelierColors.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final api = ref.read(apiServiceProvider);
        await api.deleteSong(song.id);
        _showStatus('✅ Deleted "${song.title}"');
        ref.invalidate(songsProvider);
        _loadStats();
        _searchLibrary(_librarySearchController.text);
      } catch (e) {
        _showStatus('❌ Delete failed: $e', isError: true);
      }
    }
  }

  Widget _buildBulkTab() {
    if (_pendingImports.isNotEmpty) {
      return _buildPreviewList();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VoltAtelierColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.download, color: VoltAtelierColors.primary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Studio Import', style: VoltAtelierTextStyles.titleLarge),
                    Text('Mass-ingest audio tracks via direct links.', style: VoltAtelierTextStyles.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.listPlus, size: 18, color: VoltAtelierColors.primary),
                    const SizedBox(width: 12),
                    Text('Paste Media Links', style: VoltAtelierTextStyles.bodyMediumBold),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _bulkController,
                  maxLines: 10,
                  style: VoltAtelierTextStyles.input.copyWith(fontSize: 13, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    hintText: 'https://cdn.example.com/audio/chill_vibes.mp3\nhttps://storage.googleapis.com/music-vault/track2.m4a',
                    hintStyle: VoltAtelierTextStyles.inputHint.copyWith(color: VoltAtelierColors.onSurfaceVariant.withValues(alpha: 0.3)),
                    filled: true,
                    fillColor: VoltAtelierColors.background.withValues(alpha: 0.5),
                    contentPadding: const EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: VoltAtelierColors.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: VoltAtelierColors.primary, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isBulkImporting ? null : _processLinkImport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VoltAtelierColors.primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: _isBulkImporting
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(LucideIcons.sparkles, size: 18),
                              const SizedBox(width: 12),
                              Text('Scan & Extract Metadata', style: VoltAtelierTextStyles.buttonPrimary),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          _buildImportTips(),
        ],
      ),
    );
  }

  Widget _buildPreviewList() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _pendingImports = []),
                icon: const Icon(LucideIcons.arrowLeft),
                color: VoltAtelierColors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Import Preview', style: VoltAtelierTextStyles.titleLarge),
                    Text('${_pendingImports.length} tracks detected and parsed', style: VoltAtelierTextStyles.bodySmall),
                  ],
                ),
              ),
              _buildBatchStatusChip(),
            ],
          ),
        ),
        
        // Bulk Edit Section
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: VoltAtelierColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: VoltAtelierColors.primary.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: VoltAtelierColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(LucideIcons.edit3, size: 16, color: VoltAtelierColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Text('Batch Edit Fields', style: VoltAtelierTextStyles.bodyMediumBold.copyWith(color: VoltAtelierColors.primary)),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => setState(() => _pendingImports = []),
                    icon: const Icon(LucideIcons.trash2, size: 14, color: Colors.redAccent),
                    label: Text('Clear All', style: VoltAtelierTextStyles.bodySmall.copyWith(color: Colors.redAccent)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _field(_bulkArtistController, 'Default Artist', LucideIcons.user)),
                  const SizedBox(width: 12),
                  Expanded(child: _field(_bulkGenreController, 'Default Genre', LucideIcons.tag)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(child: _field(_bulkCoverController, 'Default Cover URL', LucideIcons.image)),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _applyBulkToAll,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VoltAtelierColors.primary,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Apply All'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SizedBox(height: 16),

        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _pendingImports.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final song = _pendingImports[index];
              final status = song['status'];
              
              return GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildStatusIndicator(status),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            initialValue: song['title'],
                            style: VoltAtelierTextStyles.cardTitle,
                            onChanged: (val) => song['title'] = val,
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Track Title',
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.x, size: 18),
                          onPressed: () => setState(() => _pendingImports.removeAt(index)),
                        ),
                      ],
                    ),
                    const Divider(height: 16, thickness: 0.5, color: VoltAtelierColors.outlineVariant),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: song['artist'],
                            style: VoltAtelierTextStyles.bodySmall,
                            onChanged: (val) => song['artist'] = val,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(LucideIcons.user, size: 14),
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Artist',
                            ),
                          ),
                        ),
                        Expanded(
                          child: TextFormField(
                            initialValue: song['genre'],
                            style: VoltAtelierTextStyles.bodySmall,
                            onChanged: (val) => song['genre'] = val,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(LucideIcons.tag, size: 14),
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Genre',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isBulkImporting ? null : _confirmBulkAdd,
              child: _isBulkImporting
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                  : const Text('Confirm Import'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(String status) {
    switch (status) {
      case 'valid':
        return const Icon(LucideIcons.checkCircle2, color: Colors.greenAccent, size: 18);
      case 'invalid':
        return const Icon(LucideIcons.alertCircle, color: Colors.redAccent, size: 18);
      case 'checking':
        return const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: VoltAtelierColors.primary));
      default:
        return const Icon(LucideIcons.helpCircle, color: VoltAtelierColors.onSurfaceVariant, size: 18);
    }
  }

  Future<void> _confirmBulkAdd() async {
    setState(() => _isBulkImporting = true);
    try {
      final api = ref.read(apiServiceProvider);
      
      // Prepare the final list, excluding invalid ones if needed or just sending all
      // We'll send all that the user didn't remove
      final result = await api.addSongsBulk(_pendingImports);
      final added = result['added'] ?? 0;
      _showStatus('✅ Successfully imported $added tracks!');
      setState(() {
        _pendingImports = [];
        _bulkController.clear();
        _bulkArtistController.clear();
        _bulkGenreController.clear();
        _bulkCoverController.clear();
      });
      ref.invalidate(songsProvider);
      _loadStats();
    } catch (e) {
      _showStatus('❌ Bulk import failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isBulkImporting = false);
    }
  }

  Future<void> _processLinkImport() async {
    final text = _bulkController.text.trim();
    if (text.isEmpty) {
      _showStatus('❌ Paste at least one link.', isError: true);
      return;
    }

    // Attempt to parse as JSON first (backward compatibility)
    if (text.startsWith('[') && text.endsWith(']')) {
      await _bulkImport(); 
      return;
    }

    final links = text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    
    setState(() => _isBulkImporting = true);
    try {
      final songsToImport = <Map<String, dynamic>>[];
      
      for (final link in links) {
        String title = 'New Track';
        String? artist;
        
        try {
          // Advanced metadata extraction
          final uri = Uri.parse(link);
          final filename = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : 'track';
          
          // Remove extension and clean up
          var cleanName = filename
            .replaceAll(RegExp(r'\.(mp3|m4a|wav|ogg|aac|flac)$', caseSensitive: false), '')
            .replaceAll(RegExp(r'%20'), ' ')
            .replaceAll('_', ' ')
            .replaceAll('-', ' ');

          // Try to split "Artist - Title" patterns
          if (cleanName.contains(' - ')) {
            final parts = cleanName.split(' - ');
            artist = parts[0].trim();
            cleanName = parts[1].trim();
          }

          title = cleanName.trim();
          if (title.length > 2) {
             title = title[0].toUpperCase() + title.substring(1);
          }
          if (artist != null && artist.length > 2) {
            artist = artist[0].toUpperCase() + artist.substring(1);
          }
        } catch (_) {}

        songsToImport.add({
          'title': title,
          'artist': artist ?? 'Various Artists',
          'genre': 'Unknown',
          'file_url': link,
          'status': 'unchecked', 
        });
      }

      setState(() {
        _pendingImports = songsToImport;
      });
      
      // Auto-validate after scanning
      _validatePendingLinks();
    } catch (e) {
      _showStatus('❌ Scan failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isBulkImporting = false);
    }
  }

  Future<void> _validatePendingLinks() async {
    for (int i = 0; i < _pendingImports.length; i++) {
      if (!mounted) return;
      
      setState(() {
        _pendingImports[i]['status'] = 'checking';
      });

      try {
        final url = _pendingImports[i]['file_url'];
        final isValid = await _checkLinkValidity(url);
        
        if (mounted) {
          setState(() {
            _pendingImports[i]['status'] = isValid ? 'valid' : 'invalid';
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _pendingImports[i]['status'] = 'invalid';
          });
        }
      }
    }
  }

  Future<bool> _checkLinkValidity(String url) async {
    try {
      final uri = Uri.parse(url);
      if (!uri.hasScheme || !uri.hasAuthority) return false;
      
      // We'll use the Dio instance from the API service if possible, or just a new one
      // Since this is for validation, a simple HEAD request is best.
      final dio = ref.read(apiServiceProvider).dio; // Assuming the service exposes it, or we can use a local one
      
      final response = await dio.head(
        url,
        options: Options(
          followRedirects: true,
          validateStatus: (status) => status! < 400,
          receiveTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
        ),
      );

      // Check content type if available
      final contentType = response.headers.value('content-type')?.toLowerCase() ?? '';
      final isAudio = contentType.contains('audio/') || 
                     contentType.contains('application/octet-stream') ||
                     url.toLowerCase().contains('.mp3') ||
                     url.toLowerCase().contains('.m4a');

      return response.statusCode == 200 && isAudio;
    } catch (e) {
      // Fallback to simple heuristic if HEAD fails (some servers block HEAD)
      final lowerUrl = url.toLowerCase();
      return lowerUrl.endsWith('.mp3') || 
             lowerUrl.endsWith('.m4a') || 
             lowerUrl.contains('firebasestorage') ||
             lowerUrl.contains('googleusercontent');
    }
  }

  Widget _buildBatchStatusChip() {
    int valid = _pendingImports.where((s) => s['status'] == 'valid').length;
    int invalid = _pendingImports.where((s) => s['status'] == 'invalid').length;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: VoltAtelierColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: VoltAtelierColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (valid > 0) ...[
            const Icon(LucideIcons.checkCircle2, color: Colors.greenAccent, size: 14),
            const SizedBox(width: 4),
            Text('$valid', style: VoltAtelierTextStyles.bodySmall.copyWith(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
          ],
          if (valid > 0 && invalid > 0) const SizedBox(width: 8),
          if (invalid > 0) ...[
            const Icon(LucideIcons.alertCircle, color: Colors.redAccent, size: 14),
            const SizedBox(width: 4),
            Text('$invalid', style: VoltAtelierTextStyles.bodySmall.copyWith(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ],
        ],
      ),
    );
  }

  void _applyBulkToAll() {
    final artist = _bulkArtistController.text.trim();
    final genre = _bulkGenreController.text.trim();
    final cover = _bulkCoverController.text.trim();

    if (artist.isEmpty && genre.isEmpty && cover.isEmpty) return;

    setState(() {
      for (var song in _pendingImports) {
        if (artist.isNotEmpty) song['artist'] = artist;
        if (genre.isNotEmpty) song['genre'] = genre;
        if (cover.isNotEmpty) song['cover_image'] = cover;
      }
    });
    
    _showStatus('✅ Applied bulk changes to ${_pendingImports.length} tracks.');
  }

  Widget _buildImportTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Curator Tips', style: VoltAtelierTextStyles.titleLarge),
        const SizedBox(height: 16),
        _tipItem(LucideIcons.check, 'Direct MP3 links work best for immediate playback.'),
        _tipItem(LucideIcons.check, 'Titles are automatically extracted from filenames.'),
        _tipItem(LucideIcons.check, 'Bulk import supports JSON arrays for advanced metadata.'),
      ],
    );
  }

  Widget _tipItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: VoltAtelierColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: VoltAtelierTextStyles.bodySmall)),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon, {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        style: VoltAtelierTextStyles.input,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: VoltAtelierTextStyles.bodySmall,
          prefixIcon: Icon(icon, size: 18, color: VoltAtelierColors.onSurfaceVariant),
          filled: true,
          fillColor: VoltAtelierColors.background.withValues(alpha: 0.3),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: VoltAtelierColors.outlineVariant, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: VoltAtelierColors.outlineVariant, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: VoltAtelierColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildUserTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Manage Permissions', style: VoltAtelierTextStyles.brandTitleSmall),
          const SizedBox(height: 8),
          Text(
            'Promote other users to Admin status. This will allow them to manage music and library data.',
            style: VoltAtelierTextStyles.bodySmall.copyWith(color: VoltAtelierColors.onSurfaceVariant),
          ),
          const SizedBox(height: 32),
          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _field(
                  _promoteEmailController,
                  'User Email',
                  LucideIcons.mail,
                  keyboard: TextInputType.emailAddress,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isAdding ? null : _promoteUser,
                    child: _isAdding
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : const Text('Promote to Admin'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
