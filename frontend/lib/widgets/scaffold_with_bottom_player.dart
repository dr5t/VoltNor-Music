import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'mini_player.dart';

class ScaffoldWithBottomPlayer extends StatelessWidget {
  const ScaffoldWithBottomPlayer({super.key, required this.child});

  final Widget child;

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/search');
        break;
      case 2:
        context.go('/playlists');
        break;
    }
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/search')) return 1;
    if (location.startsWith('/playlists')) return 2;
    return 0; // Default to Home
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: Stack(
        children: [
          // The main content of the current route
          Positioned.fill(
            // We adding padding so list doesn't get obscured globally by the miniplayer
            child: Padding(
              padding: const EdgeInsets.only(bottom: 80.0), 
              child: child,
            ),
          ),
          // The Mini Player docked at the bottom inside the content area
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MiniPlayer(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => _onItemTapped(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.listMusic),
            label: 'Playlists',
          ),
        ],
      ),
    );
  }
}
