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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: VoltAtelierColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Icon(LucideIcons.settings2, size: 20, color: VoltAtelierColors.primary),
            const SizedBox(width: 12),
            Text('Studio Control', style: VoltAtelierTextStyles.brandTitleMedium),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: VoltAtelierColors.primary,
          labelColor: VoltAtelierColors.primary,
          unselectedLabelColor: VoltAtelierColors.onSurfaceVariant,
          labelStyle: VoltAtelierTextStyles.bodySmallPrimary.copyWith(fontSize: 13),
          unselectedLabelStyle: VoltAtelierTextStyles.bodySmall.copyWith(fontSize: 13),
          tabs: const [
            Tab(icon: Icon(LucideIcons.plus, size: 18), text: 'Add Single'),
            Tab(icon: Icon(LucideIcons.fileJson, size: 18), text: 'Bulk Import'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Stats bar
          if (_stats != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: VoltAtelierColors.primary.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const Icon(LucideIcons.database, size: 16, color: VoltAtelierColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    '${_stats!['total'] ?? 0} tracks  •  ${(_stats!['genres'] as List?)?.length ?? 0} genres  •  ${_stats!['artistCount'] ?? 0} artists',
                    style: VoltAtelierTextStyles.bodySmallPrimary,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _loadStats,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(LucideIcons.refreshCw, size: 14, color: VoltAtelierColors.primary),
                  ),
                ],
              ),
            ),
          // Status message
          if (_statusMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              color: _statusMessage!.startsWith('❌')
                  ? Colors.redAccent.withValues(alpha: 0.15)
                  : VoltAtelierColors.primary.withValues(alpha: 0.15),
              child: Text(
                _statusMessage!,
                style: VoltAtelierTextStyles.bodySmall.copyWith(
                  color: _statusMessage!.startsWith('❌') ? Colors.redAccent : VoltAtelierColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Expanded(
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
    );
  }

  Widget _buildSingleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add a song by pasting its MP3 link.',
              style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 20),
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
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isAdding ? null : _addSingle,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _isAdding
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Text('Add Song', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Paste a JSON array of songs to import in bulk.',
              style: TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white10),
            ),
            child: const Text(
              '[{"title":"Song","artist":"Artist","file_url":"https://...mp3"}]',
              style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontFamily: 'monospace'),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bulkController,
            maxLines: 12,
            style: const TextStyle(fontSize: 13, fontFamily: 'monospace', color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Paste JSON array here...',
              hintStyle: const TextStyle(color: Colors.white24),
              filled: true,
              fillColor: const Color(0xFF141414),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.greenAccent)),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isBulkImporting ? null : _bulkImport,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _isBulkImporting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Text('Import All', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon, {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white38, fontSize: 14),
          prefixIcon: Icon(icon, size: 18, color: Colors.white24),
          filled: true,
          fillColor: const Color(0xFF141414),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.greenAccent)),
        ),
      ),
    );
  }
}
