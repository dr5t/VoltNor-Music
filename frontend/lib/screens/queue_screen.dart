import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sequenceState = ref.watch(sequenceStateProvider).value;
    final audioService = ref.watch(audioServiceProvider);

    if (sequenceState == null || sequenceState.sequence.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A0A0F),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Queue'),
        ),
        body: const Center(child: Text('No upcoming tracks.', style: TextStyle(color: Colors.white))),
      );
    }

    final int currentIndex = sequenceState.currentIndex!;
    final sequence = sequenceState.sequence;

    // Split into currently playing and upcoming
    final currentItem = sequence[currentIndex];
    final upcomingItems = sequence.sublist(currentIndex + 1);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Queue'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Now Playing', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          SliverToBoxAdapter(
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: currentItem.tag.artUri != null
                    ? Image.network(currentItem.tag.artUri.toString(), width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c, e, s) => _placeholder())
                    : _placeholder(),
              ),
              title: Text(currentItem.tag.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(currentItem.tag.artist ?? 'Unknown Artist', style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
              trailing: const Icon(Icons.equalizer, color: Color(0xFF1DB954)),
            ),
          ),
          if (upcomingItems.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 32.0, 16.0, 16.0),
                child: Text('Next Up', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          if (upcomingItems.isNotEmpty)
            SliverReorderableList(
              itemCount: upcomingItems.length,
              itemBuilder: (context, index) {
                final item = upcomingItems[index];
                // The actual index in the sequence
                final realIndex = currentIndex + 1 + index;
                // Unique key for ReorderableList and Dismissible
                final itemKey = ValueKey('${item.tag.id}_$realIndex');
                
                return Dismissible(
                  key: itemKey,
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    audioService.removeQueueItem(realIndex);
                  },
                  child: ReorderableDragStartListener(
                    index: index,
                    child: ListTile(
                      key: itemKey,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: item.tag.artUri != null
                            ? Image.network(item.tag.artUri.toString(), width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c, e, s) => _placeholder())
                            : _placeholder(),
                      ),
                      title: Text(item.tag.title, style: const TextStyle(color: Colors.white)),
                      subtitle: Text(item.tag.artist ?? 'Unknown Artist', style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
                      trailing: const Icon(Icons.drag_handle, color: Colors.grey),
                    ),
                  ),
                );
              },
              onReorder: (oldIndex, newIndex) {
                // These are relative to upcomingItems
                audioService.moveQueueItem(currentIndex + 1 + oldIndex, currentIndex + 1 + newIndex);
              },
            ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(width: 50, height: 50, color: Colors.grey[800], child: const Icon(Icons.music_note, color: Colors.white));
  }
}
