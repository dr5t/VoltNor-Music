import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.asData?.value;

    return Scaffold(
      backgroundColor: VoltAtelierColors.background,
      appBar: AppBar(
        title: Text('Account', style: VoltAtelierTextStyles.brandTitleSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.logOut, color: Colors.redAccent, size: 20),
            onPressed: () {
              ref.read(authStateProvider.notifier).logout();
              context.go('/login');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          _buildProfileHeader(context, user),
          const SizedBox(height: 32),
          
          if (user?.isAdmin ?? false) ...[
            _buildSettingsSection(
              context,
              title: 'MANAGEMENT',
              items: [
                _SettingsItem(
                  icon: LucideIcons.settings2, 
                  title: 'Studio Control', 
                  subtitle: 'Manage tracks and bulk imports',
                  onTap: () => context.push('/admin'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('ADMIN', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],

          _buildSettingsSection(
            context,
            title: 'Account',
            items: [
              _SettingsItem(icon: LucideIcons.user, title: 'Personal Information', onTap: () {}),
              _SettingsItem(icon: LucideIcons.creditCard, title: 'Subscription', subtitle: 'Premium Individual', onTap: () {}),
            ],
          ),
          const SizedBox(height: 24),
          _buildSettingsSection(
            context,
            title: 'Preferences',
            items: [
              _SettingsItem(icon: LucideIcons.music, title: 'Audio Quality', onTap: () {}, trailing: Text('Very High', style: VoltAtelierTextStyles.bodySmallPrimary)),
              _SettingsItem(icon: LucideIcons.download, title: 'Downloads', onTap: () {}),
              _SettingsItem(icon: LucideIcons.bell, title: 'Notifications', onTap: () {}),
            ],
          ),
          const SizedBox(height: 24),
          _buildSettingsSection(
            context,
            title: 'Other',
            items: [
              _SettingsItem(icon: LucideIcons.info, title: 'About Shaurya Music', onTap: () {}),
              _SettingsItem(icon: LucideIcons.helpCircle, title: 'Support', onTap: () {}),
            ],
          ),
          const SizedBox(height: 48),
          Center(
            child: Text(
              'Shaurya Music v1.0.0',
              style: VoltAtelierTextStyles.caption,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, dynamic user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            VoltAtelierColors.primaryContainer.withValues(alpha: 0.8),
            VoltAtelierColors.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: VoltAtelierColors.primaryContainer.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white10,
                backgroundImage: user?.avatar != null && user!.avatar!.isNotEmpty
                    ? NetworkImage(user.avatar!)
                    : const NetworkImage('https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=150&h=150'),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.camera, size: 14, color: Colors.black),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            user?.name ?? 'Shaurya Tiwari',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Plus Jakarta Sans',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? 'shaurya@example.com',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.7),
              fontFamily: 'Manrope',
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.crown, color: Colors.amber[400], size: 16),
                const SizedBox(width: 8),
                Text(
                  user?.isAdmin ?? false ? 'Studio Admin' : 'Premium Member', 
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, {required String title, required List<_SettingsItem> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8.0, bottom: 12),
          child: Text(
            title.toUpperCase(),
            style: VoltAtelierTextStyles.label.copyWith(letterSpacing: 2),
          ),
        ),
        GlassContainer(
          opacity: 0.05,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: items.map((item) {
              final isLast = items.last == item;
              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: VoltAtelierColors.primaryContainer.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(item.icon, color: VoltAtelierColors.primaryContainer, size: 18),
                    ),
                    title: Text(item.title, style: VoltAtelierTextStyles.bodyMediumBold),
                    subtitle: item.subtitle != null 
                        ? Text(item.subtitle!, style: VoltAtelierTextStyles.caption)
                        : null,
                    trailing: item.trailing ?? const Icon(LucideIcons.chevronRight, color: Colors.white24, size: 18),
                    onTap: item.onTap,
                  ),
                  if (!isLast) Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 56),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _SettingsItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  _SettingsItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.trailing,
  });
}

