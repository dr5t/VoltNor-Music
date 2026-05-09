import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

class PermissionDialog extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback onDeny;
  final bool isPermanent;

  const PermissionDialog({
    super.key,
    required this.onAllow,
    required this.onDeny,
    this.isPermanent = false,
  });

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04), // glass color
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: VoltAtelierColors.primaryContainer.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.shieldCheck,
                  color: VoltAtelierColors.primaryContainer,
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                isPermanent ? 'Permission Denied Permanently' : 'Permission Required',
                textAlign: TextAlign.center,
                style: VoltAtelierTextStyles.brandTitleMedium.copyWith(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isPermanent 
                  ? 'Access to storage has been permanently denied. Please enable it in your device settings to access your local music vault.'
                  : 'Volt Atelier needs permission to access your local audio storage to find and play your .mp3 and .wav files.',
                textAlign: TextAlign.center,
                style: VoltAtelierTextStyles.bodyLarge.copyWith(height: 1.5, color: VoltAtelierColors.onSurfaceVariant),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onAllow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VoltAtelierColors.primaryContainer,
                    foregroundColor: VoltAtelierColors.onPrimaryContainer,
                  ),
                  child: Text(
                    isPermanent ? 'Open Settings' : 'Allow Access',
                    style: VoltAtelierTextStyles.buttonPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: onDeny,
                  child: Text(
                    'Cancel',
                    style: VoltAtelierTextStyles.bodyLarge.copyWith(
                      color: VoltAtelierColors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
