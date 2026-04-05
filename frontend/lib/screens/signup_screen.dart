import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  void _submit() async {
    final apiService = ref.read(apiServiceProvider);
    
    setState(() => _isLoading = true);
    
    try {
      await apiService.signup(
        _nameController.text.trim(),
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: VoltAtelierColors.primaryContainer),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Volt Atelier',
          style: VoltAtelierTextStyles.brandTitleMedium,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24.0),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: VoltAtelierColors.surfaceContainerHigh),
                image: const DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=100&h=100'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          // Background Gradient 1
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: VoltAtelierColors.background),
                Opacity(
                  opacity: 0.3,
                  child: Image.network(
                    'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?auto=format&fit=crop&q=80&w=1000',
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
                        VoltAtelierColors.background.withOpacity(0.6),
                        VoltAtelierColors.background,
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.6,
              height: MediaQuery.of(context).size.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: VoltAtelierColors.primaryContainer.withOpacity(0.05),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.1,
            left: -50,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.4,
              height: MediaQuery.of(context).size.width * 0.4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: VoltAtelierColors.primaryContainer.withOpacity(0.1),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'MEMBERS ONLY',
                      style: VoltAtelierTextStyles.labelWide,
                    ),
                    const SizedBox(height: 16),
                    Text.rich(
                      TextSpan(
                        text: 'Join the\n',
                        style: VoltAtelierTextStyles.brandTitleLight,
                        children: [
                          TextSpan(
                            text: 'Collective',
                            style: VoltAtelierTextStyles.collectiveItalic,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Access the curated sonic experience crafted for the auditory purist.',
                      style: VoltAtelierTextStyles.bodyLarge,
                    ),
                    const SizedBox(height: 48),
                    _buildLabel('Full Name'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _nameController,
                      hint: 'Enter your name',
                    ),
                    const SizedBox(height: 24),
                    _buildLabel('Email Address'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _emailController,
                      hint: 'name@example.com',
                    ),
                    const SizedBox(height: 24),
                    _buildLabel('Create Password'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _passwordController,
                      hint: 'Minimum 8 characters',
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
                                  'Create Account',
                                  style: VoltAtelierTextStyles.buttonSecondary,
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.east, size: 20),
                              ],
                            ),
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: GestureDetector(
                        onTap: () => context.pop(), // Go back to login
                        child: Text.rich(
                          TextSpan(
                            text: 'Already have an account? ',
                            style: VoltAtelierTextStyles.bodySmall,
                            children: [
                              TextSpan(
                                text: 'Login',
                                style: VoltAtelierTextStyles.bodySmallPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: VoltAtelierColors.surfaceContainerHigh)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'OR CONNECT WITH',
                            style: VoltAtelierTextStyles.caption,
                          ),
                        ),
                        const Expanded(child: Divider(color: VoltAtelierColors.surfaceContainerHigh)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(child: _buildGoogleButton()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildSocialButton(Icons.apple)),
                      ],
                    ),
                    const SizedBox(height: 48),
                    Text.rich(
                      TextSpan(
                        text: 'By creating an account, you agree to Volt Atelier\'s ',
                        style: VoltAtelierTextStyles.legal,
                        children: [
                          TextSpan(
                            text: 'Terms of Service',
                            style: VoltAtelierTextStyles.legalLink,
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: VoltAtelierTextStyles.legalLink,
                          ),
                          const TextSpan(text: '.'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: Text(
        text.toUpperCase(),
        style: VoltAtelierTextStyles.label,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
  }) {
    return GlassContainer(
      opacity: 0.1,
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        controller: controller,
        obscureText: isPassword && _obscurePassword,
        style: VoltAtelierTextStyles.input,
        decoration: InputDecoration(
          hintText: hint,
          fillColor: Colors.transparent,
          hintStyle: VoltAtelierTextStyles.inputHint,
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
          suffixIcon: isPassword ? IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility : Icons.visibility_off, 
              color: VoltAtelierColors.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ) : null,
        ),
      ),
    );
  }

  Widget _buildSocialButton(IconData icon) {
    return GlassContainer(
      opacity: 0.05,
      padding: const EdgeInsets.symmetric(vertical: 12),
      borderRadius: BorderRadius.circular(12),
      child: Center(
        child: Icon(icon, color: VoltAtelierColors.onSurface, size: 24),
      ),
    );
  }

  Widget _buildGoogleButton() {
    return GlassContainer(
      opacity: 0.05,
      padding: const EdgeInsets.symmetric(vertical: 12),
      borderRadius: BorderRadius.circular(12),
      child: Center(
        child: Icon(Icons.g_mobiledata, color: VoltAtelierColors.onSurface, size: 28),
      ),
    );
  }
}
