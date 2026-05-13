import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  double _getPasswordStrength(String password) {
    if (password.isEmpty) return 0;
    double strength = 0;
    if (password.length >= 6) strength += 0.2;
    if (password.length >= 8) strength += 0.15;
    if (password.length >= 12) strength += 0.15;
    if (password.contains(RegExp(r'[A-Z]'))) strength += 0.15;
    if (password.contains(RegExp(r'[a-z]'))) strength += 0.1;
    if (password.contains(RegExp(r'[0-9]'))) strength += 0.15;
    if (password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) strength += 0.1;
    return strength.clamp(0.0, 1.0);
  }

  String _getStrengthLabel(double strength) {
    if (strength <= 0) return '';
    if (strength < 0.3) return 'Weak';
    if (strength < 0.6) return 'Fair';
    if (strength < 0.8) return 'Good';
    return 'Strong';
  }

  Color _getStrengthColor(double strength) {
    if (strength < 0.3) return Colors.redAccent;
    if (strength < 0.6) return Colors.orangeAccent;
    if (strength < 0.8) return Colors.amberAccent;
    return Colors.greenAccent;
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final apiService = ref.read(apiServiceProvider);

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await apiService.signup(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (mounted) {
        ref.read(authStateProvider.notifier).setUser(user);
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        String msg = 'Signup failed. Please try again.';
        if (e.toString().contains('already exists')) {
          msg = 'An account with this email already exists.';
        } else if (e.toString().contains('SocketException') || e.toString().contains('connection')) {
          msg = 'Server unavailable. Check your connection.';
        }
        setState(() => _errorMessage = msg);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _socialSignup(String provider) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Real $provider signup coming soon!'),
        backgroundColor: VoltAtelierColors.surfaceContainerHigh,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final passwordStrength = _getPasswordStrength(_passwordController.text);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Premium Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1DB954), // Spotify Green
                    Color(0xFF191414), // Spotify Black
                    Colors.black,
                  ],
                  stops: [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ),
          
          // Subtle blur layer
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(color: Colors.black.withValues(alpha: 0.4)),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          // App Logo
                          Hero(
                            tag: 'app_logo',
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: VoltAtelierColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(LucideIcons.zap, color: Colors.black, size: 40),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Sign up for free',
                            style: VoltAtelierTextStyles.brandTitleLarge.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 40),

                          // Social Options
                          _buildSocialButton(
                            'Continue with Google', 
                            LucideIcons.layers, 
                            backgroundColor: Colors.white,
                            textColor: Colors.black,
                            onPressed: () => _socialSignup('Google'),
                          ),
                          const SizedBox(height: 12),
                          _buildSocialButton(
                            'Continue with Apple', 
                            LucideIcons.apple, 
                            backgroundColor: Colors.black,
                            textColor: Colors.white,
                            borderColor: Colors.white.withValues(alpha: 0.5),
                            onPressed: () => _socialSignup('Apple'),
                          ),

                          const SizedBox(height: 32),
                          Row(
                            children: [
                              const Expanded(child: Divider(color: VoltAtelierColors.outlineVariant, thickness: 0.5)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('OR', style: VoltAtelierTextStyles.caption.copyWith(color: VoltAtelierColors.onSurfaceVariant)),
                              ),
                              const Expanded(child: Divider(color: VoltAtelierColors.outlineVariant, thickness: 0.5)),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // Error Message
                          if (_errorMessage != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(LucideIcons.alertCircle, color: Colors.redAccent, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Name Field
                          _buildModernTextField(
                            controller: _nameController,
                            label: 'What\'s your name?',
                            hint: 'What should we call you?',
                            icon: LucideIcons.user,
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Please enter your name.';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Email Field
                          _buildModernTextField(
                            controller: _emailController,
                            label: 'What\'s your email?',
                            hint: 'name@example.com',
                            icon: LucideIcons.mail,
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Please enter your email.';
                              if (!val.contains('@')) return 'This email is invalid.';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Password Field
                          _buildModernTextField(
                            controller: _passwordController,
                            label: 'Create a password',
                            hint: 'Minimum 8 characters',
                            icon: LucideIcons.lock,
                            isPassword: true,
                            isObscure: _obscurePassword,
                            onToggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
                            onChanged: (_) => setState(() {}),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Please enter a password.';
                              if (val.length < 8) return 'Password must be at least 8 characters.';
                              return null;
                            },
                          ),

                          // Strength indicator
                          if (_passwordController.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: passwordStrength,
                                minHeight: 3,
                                backgroundColor: VoltAtelierColors.surfaceContainer,
                                valueColor: AlwaysStoppedAnimation(_getStrengthColor(passwordStrength)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                _getStrengthLabel(passwordStrength),
                                style: TextStyle(
                                  color: _getStrengthColor(passwordStrength),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          // Confirm Password
                          _buildModernTextField(
                            controller: _confirmPasswordController,
                            label: 'Confirm your password',
                            hint: 'Confirm your password',
                            icon: LucideIcons.shieldCheck,
                            isPassword: true,
                            isObscure: _obscureConfirm,
                            onToggleVisibility: () => setState(() => _obscureConfirm = !_obscureConfirm),
                            validator: (val) {
                              if (val != _passwordController.text) return 'Passwords do not match.';
                              return null;
                            },
                          ),

                          const SizedBox(height: 40),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: VoltAtelierColors.primary,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                                  : Text('Create account', style: VoltAtelierTextStyles.buttonPrimary),
                            ),
                          ),

                          const SizedBox(height: 48),

                          // Login Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Already have an account? ', style: VoltAtelierTextStyles.bodyMediumBold.copyWith(color: VoltAtelierColors.onSurfaceVariant)),
                              GestureDetector(
                                onTap: () => context.pop(),
                                child: Text(
                                  'Log in.',
                                  style: VoltAtelierTextStyles.bodyMediumBold.copyWith(
                                    color: VoltAtelierColors.onSurface,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),

                          // Legal
                          Text(
                            'By clicking on Sign up, you agree to Volt\'s Terms and Conditions of Use.',
                            style: VoltAtelierTextStyles.caption.copyWith(fontSize: 11, color: VoltAtelierColors.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isObscure = false,
    VoidCallback? onToggleVisibility,
    void Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VoltAtelierTextStyles.bodyMediumBold.copyWith(fontSize: 14, color: VoltAtelierColors.onSurface),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword && isObscure,
          validator: validator,
          onChanged: onChanged,
          style: VoltAtelierTextStyles.input,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: VoltAtelierTextStyles.inputHint.copyWith(color: VoltAtelierColors.onSurfaceVariant.withValues(alpha: 0.4)),
            filled: true,
            fillColor: VoltAtelierColors.surfaceContainer.withValues(alpha: 0.5),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            prefixIcon: Icon(icon, size: 18, color: VoltAtelierColors.onSurfaceVariant),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      isObscure ? LucideIcons.eyeOff : LucideIcons.eye,
                      color: VoltAtelierColors.onSurfaceVariant,
                      size: 18,
                    ),
                    onPressed: onToggleVisibility,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: VoltAtelierColors.outlineVariant.withValues(alpha: 0.5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: VoltAtelierColors.outlineVariant.withValues(alpha: 0.5)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: VoltAtelierColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton(
    String label, 
    IconData icon, {
    required Color backgroundColor,
    required Color textColor,
    Color? borderColor,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          side: BorderSide(color: borderColor ?? Colors.transparent, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Icon(icon, color: textColor, size: 24),
            ),
            Text(
              label,
              style: VoltAtelierTextStyles.bodyMediumBold.copyWith(color: textColor, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
