import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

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
      backgroundColor: const Color(0xFF131313),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: VoltAtelierColors.primary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Volt Atelier',
          style: GoogleFonts.newsreader(
            fontSize: 24,
            fontStyle: FontStyle.italic,
            color: Colors.white,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24.0),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade700),
                image: const DecorationImage(
                  image: NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuBV9JkzZPE0QNIxRGbr-jlHkI3-tYYWdaQxE1Ge2XrQ4Hye7aLYtlRQmYaB0xai43Uo3Phy-gDYmjPBBERfVEjz8UIS6MULeulCbJLPDmdkAysrGJlmRgXOFY5cc51R878iYaHYWUr-tG0dXzp3za0A3gcPdQ3TSo3_P4MSws8VghgeYV2QM8iaEJUkuS_aqsX0KCxQgXx_H5Ww5t5aOy-Art1LmHuJji0Gfb6xVmk5oaOFx1XIwCW8bB0btusjBlgVO1ngCYoD-aQO'),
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
                Container(color: const Color(0xFF131313)),
                Opacity(
                  opacity: 0.3,
                  child: Image.network(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuDfCgZFTOE0erfvXcmYlKJcXdE5LfNcc_lcLJ-mEErxgg-5Gqy793wfuwe3RA-bhvMAemyPpSvz1G9DWnwZLPMUYWF_XuqeSI_DjJu1SJpbPEP5HcfV_CaCUaF1xO7dQZDFfRNcVTmrh4oHGB-yIzC8e3Lt8p7VmYSWqSb09g7NKHWZGNKw3FFUxvF_GJblprDizp32XUT9ptbAWTIc2PDMWkiALyGazJxXpM7jCoxUvB1RYN_GhcrKaRznkiSMZH6a8nfJIkW3wPsb',
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0x99131313),
                        Color(0xFF131313),
                      ],
                      stops: [0.0, 0.5, 1.0],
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
                color: const Color(0xFFE6FF55).withOpacity(0.05),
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
                color: VoltAtelierColors.primary.withOpacity(0.1),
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
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3.0,
                        color: VoltAtelierColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text.rich(
                      TextSpan(
                        text: 'Join the\n',
                        style: GoogleFonts.newsreader(
                          fontSize: 48,
                          fontWeight: FontWeight.w200,
                          color: Colors.white,
                          height: 1.1,
                          letterSpacing: -1,
                        ),
                        children: [
                          TextSpan(
                            text: 'Collective',
                            style: GoogleFonts.newsreader(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Access the curated sonic experience crafted for the auditory purist.',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        color: Colors.grey.shade400,
                      ),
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
                        backgroundColor: VoltAtelierColors.primary,
                        foregroundColor: const Color(0xFF191E00),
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
                                color: Color(0xFF191E00),
                                strokeWidth: 2,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Create Account',
                                  style: GoogleFonts.newsreader(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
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
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              color: Colors.grey.shade400,
                            ),
                            children: [
                              TextSpan(
                                text: 'Login',
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: VoltAtelierColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Color(0xFF27272A))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'OR CONNECT WITH',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              letterSpacing: 2.0,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Color(0xFF27272A))),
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
                        text: 'By creating an account, you agree to Shaurya Music\'s ',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                          height: 1.5,
                          letterSpacing: 0.5,
                        ),
                        children: [
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(color: Colors.grey.shade300),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(color: Colors.grey.shade300),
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
        style: GoogleFonts.manrope(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 2.0,
          color: Colors.grey.shade500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword && _obscurePassword,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF52525B)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: InputBorder.none,
              suffixIcon: isPassword ? IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off, 
                  color: Colors.grey.shade500,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ) : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton(IconData icon) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildGoogleButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAwORpqhSRveOB08vZ1ChrZGEa9zh3Ekg6vRgdEoagpXRnk7ZCnrnhEenScx-ErNEJABKOcROb2D6mi20IMhuYz7xLyTD4TIPROW4-2aI-GSoCQx3i-8y1R-zkAi-HUE78VwkUVfXECN6wiE83lezBZa8Do9H5rOreoSecnN6TM21tfoWNf_XH5dri8x8NEmG5YmrRnhEIRo9eYt7Ha9Xrh3SZ4-NfOscNk17BjtDRxqTFdfS_fiw31ESTkQ_TN49gbx8jCbONzoDIk',
              width: 20,
              height: 20,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
