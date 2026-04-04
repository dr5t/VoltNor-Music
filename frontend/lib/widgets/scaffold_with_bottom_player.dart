import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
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
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(top: 0),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(48),
            topRight: Radius.circular(48),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 20,
              spreadRadius: 5,
            )
          ]
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(48),
            topRight: Radius.circular(48),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              color: const Color(0xFF171717).withOpacity(0.6),
              padding: const EdgeInsets.only(top: 12, bottom: 24, left: 16, right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(4, (index) {
                  final isSelected = selectedIndex == index;
                  return GestureDetector(
                    onTap: () => _onItemTapped(context, index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: isSelected 
                        ? BoxDecoration(
                            color: const Color(0xFF262626).withOpacity(0.8),
                            borderRadius: BorderRadius.circular(9999),
                          )
                        : const BoxDecoration(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icons[index],
                            color: isSelected ? VoltAtelierColors.primary : Colors.grey.shade500,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            labels[index].toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: isSelected ? VoltAtelierColors.primary : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
