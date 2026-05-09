import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:ui';
import 'mini_player.dart';
import '../theme/app_theme.dart';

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
        context.go('/library');
        break;
      case 3:
        context.go('/subscription');
        break;
    }
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/search')) return 1;
    if (location.startsWith('/library')) return 2;
    if (location.startsWith('/subscription')) return 3;
    return 0; // Default to Home
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    // Using Lucide icons as fallback for material symbols
    final List<IconData> icons = [
      LucideIcons.home,
      LucideIcons.compass,
      LucideIcons.library,
      LucideIcons.medal,
    ];
    final List<String> labels = ['Home', 'Explore', 'Library', 'Premium'];

    return Scaffold(
      extendBody: true, // Allows body to extend behind the translucent bottom nav
      body: Stack(
        children: [
          Positioned.fill(
             // padding: bottom bar height + mini player height
            child: Padding(
              padding: const EdgeInsets.only(bottom: 140.0), 
              child: child,
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 80, // slightly above the bottom nav
            child: MiniPlayer(),
          ),
        ],
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black,
                Colors.black.withValues(alpha: 0.9),
                Colors.transparent,
              ],
            ),
          ),
          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            currentIndex: selectedIndex,
            onTap: (index) => _onItemTapped(context, index),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.grey.shade500,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            items: [
              BottomNavigationBarItem(
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Icon(selectedIndex == 0 ? LucideIcons.home : LucideIcons.home), // Could use solid vs outline if available
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Icon(LucideIcons.search),
                ),
                label: 'Search',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Icon(LucideIcons.library),
                ),
                label: 'Your Library',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Icon(LucideIcons.crown), // Use something resembling premium
                ),
                label: 'Premium',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
