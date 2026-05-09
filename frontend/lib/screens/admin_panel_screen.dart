import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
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

  // Bulk import controller
  final _bulkController = TextEditingController();

  bool _isAdding = false;
  bool _isBulkImporting = false;
  String? _statusMessage;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStats();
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
      return Scaffold(
        backgroundColor: VoltAtelierColors.background,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Center(
          child: Text('Access Denied. Admins only.', style: VoltAtelierTextStyles.bodyLarge),
        ),
      );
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
                      Tab(text: 'Single Track'),
                      Tab(text: 'Bulk Import'),
                    ],
                  ),
                ),
                
                SizedBox(
                  height: MediaQuery.of(context).size.height - 250,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSingleTab(),
                      _buildBulkTab(),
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

  Widget _buildSingleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Studio Input', style: VoltAtelierTextStyles.titleLarge),
          const SizedBox(height: 4),
          Text('Add a song by pasting its MP3 link.', style: VoltAtelierTextStyles.bodySmall),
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
                        : const Text('Add Track to Studio'),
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
            Text('Recent Tracks', style: VoltAtelierTextStyles.titleLarge),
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
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final song = recent[index];
                return GlassContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          song.coverImage,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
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
      } catch (e) {
        _showStatus('❌ Delete failed: $e', isError: true);
      }
    }
  }

  Widget _buildBulkTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bulk Import', style: VoltAtelierTextStyles.titleLarge),
          const SizedBox(height: 4),
          Text('Paste a JSON array of tracks to populate your library.', style: VoltAtelierTextStyles.bodySmall),
          const SizedBox(height: 24),
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VoltAtelierColors.background.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VoltAtelierColors.outlineVariant),
                  ),
                  child: Text(
                    '[{"title":"Song","artist":"Artist","file_url":"https://...mp3"}]',
                    style: TextStyle(
                      color: VoltAtelierColors.primary,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _bulkController,
                  maxLines: 12,
                  style: VoltAtelierTextStyles.input.copyWith(fontFamily: 'monospace', fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Paste JSON array here...',
                    hintStyle: VoltAtelierTextStyles.inputHint,
                    filled: true,
                    fillColor: VoltAtelierColors.background.withValues(alpha: 0.3),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: VoltAtelierColors.outlineVariant),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isBulkImporting ? null : _bulkImport,
                    child: _isBulkImporting
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black))
                        : const Text('Execute Bulk Import'),
                  ),
                ),
              ],
            ),
          ),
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
}
