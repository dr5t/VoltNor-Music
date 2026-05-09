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

class _SignupScreenState extends ConsumerState<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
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
          msg = 'Cannot connect to server. Check your connection.';
        }
        setState(() => _errorMessage = msg);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final passwordStrength = _getPasswordStrength(_passwordController.text);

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
      ),
      body: Stack(
        children: [
          // Background Effects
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
                        VoltAtelierColors.background.withValues(alpha: 0.6),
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
                color: VoltAtelierColors.primaryContainer.withValues(alpha: 0.05),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                  child: Form(
                    key: _formKey,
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
                        const SizedBox(height: 36),

                        // Error message
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.redAccent, size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontFamily: 'Manrope'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        _buildLabel('Full Name'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _nameController,
                          hint: 'Enter your name',
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Name is required';
                            if (val.trim().length < 2) return 'Name too short';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        _buildLabel('Email Address'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _emailController,
                          hint: 'name@example.com',
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Email is required';
                            if (!val.contains('@') || !val.contains('.')) return 'Enter a valid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        _buildLabel('Create Password'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _passwordController,
                          hint: 'Minimum 6 characters',
                          isPassword: true,
                          useObscurePassword: true,
                          onChanged: (_) => setState(() {}),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Password is required';
                            if (val.length < 6) return 'At least 6 characters required';
                            return null;
                          },
                        ),

                        // Password Strength Bar
                        if (_passwordController.text.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: passwordStrength,
                                    backgroundColor: VoltAtelierColors.surfaceContainerHigh,
                                    color: _getStrengthColor(passwordStrength),
                                    minHeight: 4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _getStrengthLabel(passwordStrength),
                                style: TextStyle(
                                  color: _getStrengthColor(passwordStrength),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Manrope',
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 24),
                        _buildLabel('Confirm Password'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _confirmPasswordController,
                          hint: 'Re-enter password',
                          isPassword: true,
                          useObscureConfirm: true,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Please confirm password';
                            if (val != _passwordController.text) return 'Passwords do not match';
                            return null;
                          },
                        ),
                        const SizedBox(height: 40),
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
                            onTap: () => context.pop(),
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
                            Expanded(child: _buildSocialButton(Icons.g_mobiledata)),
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
    bool useObscurePassword = false,
    bool useObscureConfirm = false,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    final isObscured = useObscurePassword
        ? _obscurePassword
        : useObscureConfirm
            ? _obscureConfirm
            : false;

    return GlassContainer(
      opacity: 0.1,
      borderRadius: BorderRadius.circular(12),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && isObscured,
        style: VoltAtelierTextStyles.input,
        validator: validator,
        onChanged: onChanged,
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
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
          errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    isObscured ? Icons.visibility_off : Icons.visibility,
                    color: VoltAtelierColors.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() {
                      if (useObscurePassword) {
                        _obscurePassword = !_obscurePassword;
                      } else if (useObscureConfirm) {
                        _obscureConfirm = !_obscureConfirm;
                      }
                    });
                  },
                )
              : null,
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
            style: VoltAtelierTextStyles.socialButton,
          ),
        ],
      ),
    );
  }
}
