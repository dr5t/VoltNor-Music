import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _submit() async {
    final apiService = ref.read(apiServiceProvider);
    
    setState(() => _isLoading = true);
    
    try {
      await apiService.login(
        _emailController.text.trim(), 
        _passwordController.text.trim()
      );

      if (mounted) {
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoltAtelierColors.background,
      body: Stack(
        children: [
          // Background Gradient matching HTML radial-gradient
          Positioned(
            top: -150,
            left: -100,
            child: Container(
              width: MediaQuery.of(context).size.width * 1.5,
              height: MediaQuery.of(context).size.width * 1.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: VoltAtelierColors.primaryContainer.withOpacity(0.08),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 48),
                  Text(
                    'Volt Atelier',
                    style: GoogleFonts.newsreader(
                      fontSize: 32,
                      fontStyle: FontStyle.italic,
                      color: VoltAtelierColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 64),
                  Text(
                    'Welcome Back',
                    style: GoogleFonts.newsreader(
                      fontSize: 48,
                      color: VoltAtelierColors.onSurface,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Enter your credentials to access your library.',
                    style: GoogleFonts.manrope(
                      fontSize: 14,
                      color: VoltAtelierColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 48),
                  _buildLabel('Email Address'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _emailController,
                    hint: 'curator@shaurya.com',
                    icon: Icons.alternate_email,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildLabel('Password'),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'FORGOT?',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                            color: VoltAtelierColors.primaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _passwordController,
                    hint: '••••••••',
                    icon: Icons.lock_outline,
                    isPassword: true,
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VoltAtelierColors.primaryContainer,
                      foregroundColor: VoltAtelierColors.onPrimaryContainer,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: VoltAtelierColors.onPrimaryContainer,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Login',
                                style: GoogleFonts.newsreader(
                                  fontSize: 20,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w600,
                                  color: VoltAtelierColors.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, size: 20, color: VoltAtelierColors.onPrimaryContainer,),
                            ],
                          ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      const Expanded(child: Divider(color: VoltAtelierColors.surfaceContainerHigh)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR CONTINUE WITH',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            letterSpacing: 2.0,
                            color: VoltAtelierColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Expanded(child: Divider(color: VoltAtelierColors.surfaceContainerHigh)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSocialButton('Google', Icons.g_mobiledata),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                         child: _buildSocialButton('Apple', Icons.apple),
                      ),
                    ],
                  ),
                  const SizedBox(height: 64),
                  Center(
                    child: GestureDetector(
                      onTap: () => context.push('/signup'),
                      child: Text.rich(
                        TextSpan(
                          text: 'New to the atelier? ',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: VoltAtelierColors.onSurfaceVariant,
                          ),
                          children: [
                            TextSpan(
                              text: 'Join the collective',
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: VoltAtelierColors.onSurface,
                                decoration: TextDecoration.underline,
                                decorationColor: VoltAtelierColors.primaryContainer.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.manrope(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 2.0,
          color: VoltAtelierColors.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return GlassContainer(
      opacity: 0.1,
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: TextStyle(color: VoltAtelierColors.onSurface, fontFamily: GoogleFonts.manrope().fontFamily),
        decoration: InputDecoration(
          hintText: hint,
          fillColor: Colors.transparent, // Disable theme's fill, we're using GlassContainer
          hintStyle: TextStyle(color: VoltAtelierColors.onSurfaceVariant, fontFamily: GoogleFonts.manrope().fontFamily),
          suffixIcon: Icon(icon, color: VoltAtelierColors.onSurfaceVariant),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: VoltAtelierColors.primaryContainer, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton(String label, IconData icon) {
    return GlassContainer(
      opacity: 0.05,
      padding: const EdgeInsets.symmetric(vertical: 12),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: VoltAtelierColors.onSurface, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 12,
              color: VoltAtelierColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
