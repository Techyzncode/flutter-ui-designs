import 'dart:ui'; // for ImageFilter.blur

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// GLASS: a glassmorphism login screen.
///
/// What you'll learn here:
///  • BackdropFilter: blur whatever is BEHIND a widget (the frosted-glass effect)
///  • Form + GlobalKey + validator: proper input validation
///  • TextEditingController and obscureText for a show/hide password toggle
///  • A fake async "loading" state on the button

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // A GlobalKey lets us reach the Form's state to call validate().
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // `async` lets us `await` a delay without freezing the UI.
  Future<void> _submit() async {
    // validate() runs every field's validator; returns false if any fails.
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200)); // pretend network call
    // After an await the screen may have been closed; `mounted` checks it's still here.
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Welcome back! 👋'), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // extendBodyBehindAppBar lets the gradient show behind the transparent app bar.
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: Colors.white),
      body: Stack(
        children: [
          // ---- Layer 1: colourful background ----
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1E1B4B), Color(0xFF111111)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // ---- Layer 2: glowing blobs (these get blurred by the glass) ----
          const _Blob(color: AppColors.accent, size: 260, top: 80, left: -60),
          const _Blob(color: Color(0xFF8B5CF6), size: 220, top: 260, right: -50),
          const _Blob(color: Color(0xFFFBBF24), size: 160, bottom: 90, left: 40),

          // ---- Layer 3: the glass card ----
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Space.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  // ClipRRect is required: BackdropFilter blurs everything inside its
                  // clip area, so without a clip it would blur the whole screen.
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                      child: Container(
                        padding: const EdgeInsets.all(Space.xl),
                        decoration: BoxDecoration(
                          // Semi-transparent white + a thin bright border = glass.
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                        ),
                        child: _buildForm(),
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

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, // children fill the width
        children: [
          const Text(
            'Welcome back',
            style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.8),
          ),
          const SizedBox(height: Space.xs),
          Text('Log in to continue your streak.', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          const SizedBox(height: Space.xl),
          _GlassField(
            controller: _email,
            hint: 'Email',
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
            // A validator returns an error message, or null when the input is OK.
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter your email';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'That email looks wrong';
              return null;
            },
          ),
          const SizedBox(height: Space.md),
          _GlassField(
            controller: _password,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            obscure: _hidePassword,
            suffix: IconButton(
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
              icon: Icon(
                _hidePassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                color: Colors.white70,
              ),
            ),
            validator: (v) => (v ?? '').length < 6 ? 'At least 6 characters' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text('Forgot password?', style: TextStyle(color: Colors.white70)),
            ),
          ),
          const SizedBox(height: Space.sm),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _loading ? null : _submit, // null = disabled while loading
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Text('Log in', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: Space.xl),
          Row(
            children: [
              Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.2))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.md),
                child: Text('or', style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
              ),
              Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.2))),
            ],
          ),
          const SizedBox(height: Space.lg),
          const Row(
            children: [
              Expanded(child: _SocialButton(icon: Icons.g_mobiledata_rounded, label: 'Google')),
              SizedBox(width: Space.md),
              Expanded(child: _SocialButton(icon: Icons.apple_rounded, label: 'Apple')),
            ],
          ),
        ],
      ),
    );
  }
}

/// A blurred coloured circle positioned anywhere in the Stack.
class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size, this.top, this.left, this.right, this.bottom});
  final Color color;
  final double size;
  final double? top, left, right, bottom; // `double?` = may be null (not set)

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.75),
          // A big blurRadius shadow in the same colour makes the blob glow.
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 80, spreadRadius: 20)],
        ),
      ),
    );
  }
}

/// Reusable input with the glass look. Wraps TextFormField so it supports validators.
class _GlassField extends StatelessWidget {
  const _GlassField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.validator,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator; // the type of a validator function
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    // One border style reused for every state.
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c),
        );

    return TextFormField(
      controller: controller,
      validator: validator,
      obscureText: obscure, // shows •••• instead of the characters
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      cursorColor: AppColors.accent,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        enabledBorder: border(Colors.white.withValues(alpha: 0.15)),
        focusedBorder: border(AppColors.accent),
        errorBorder: border(const Color(0xFFF87171)),
        focusedErrorBorder: border(const Color(0xFFF87171)),
        errorStyle: const TextStyle(color: Color(0xFFFCA5A5)),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 24),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
