import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/vpn_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  final VoidCallback onSuccess;
  final VoidCallback onForgotPassword;
  final VoidCallback onPrivacy;

  const AuthScreen({
    super.key,
    required this.onSuccess,
    required this.onForgotPassword,
    required this.onPrivacy,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _loading = false;
  String? _error;

  final _emailCtrl = TextEditingController();
  final _nameCtrl  = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final tr = context.read<LanguageProvider>();
    final email    = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final name     = _nameCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = tr.t('errFillFields'));
      return;
    }
    if (!_isLogin && name.isEmpty) {
      setState(() => _error = tr.t('errEnterName'));
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      final auth = context.read<AuthProvider>();
      if (_isLogin) {
        await auth.login(email, password);
      } else {
        await auth.register(email, name, password);
      }
      if (!mounted) return;
      context.read<VpnProvider>().setAccountVpnConfig(auth.vpnConfig);
      widget.onSuccess();
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = tr.t('errUnexpected'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 56),

              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2340),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: const Icon(Icons.shield_rounded,
                    size: 40, color: Color(0xFF3B82F6)),
              ),

              const SizedBox(height: 28),

              Text(
                _isLogin ? lang.t('welcomeBack') : lang.t('createAccount'),
                style: GoogleFonts.syne(
                  fontSize: 28, fontWeight: FontWeight.w800,
                  color: context.textPrimary, letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _isLogin ? lang.t('loginSubtitle') : lang.t('registerSubtitle'),
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 14, color: context.textSecondary),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 36),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: Column(
                  key: ValueKey(_isLogin),
                  children: [
                    if (!_isLogin) ...[
                      _Field(
                        controller: _nameCtrl,
                        icon: Icons.person_outline_rounded,
                        hint: lang.t('fullName'),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _Field(
                      controller: _emailCtrl,
                      icon: Icons.mail_outline_rounded,
                      hint: lang.t('emailAddress'),
                      keyboard: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _Field(
                      controller: _passCtrl,
                      icon: Icons.lock_outline_rounded,
                      hint: lang.t('password'),
                      obscure: _obscure,
                      onToggle: () => setState(() => _obscure = !_obscure),
                    ),

                    if (_isLogin) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: widget.onForgotPassword,
                          child: Text(lang.t('forgotPassword'),
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF3B82F6))),
                        ),
                      ),
                    ],

                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFEF4444)
                                  .withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline_rounded,
                                color: Color(0xFFEF4444), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_error!,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: const Color(0xFFFCA5A5))),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    GestureDetector(
                      onTap: _loading ? null : _submit,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          color: _loading
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: _loading
                              ? []
                              : [
                                  BoxShadow(
                                    color: const Color(0xFF2563EB)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _isLogin ? lang.t('login') : lang.t('createAccount'),
                                      style: GoogleFonts.syne(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.arrow_forward_rounded,
                                        color: Colors.white, size: 18),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isLogin
                        ? lang.t('noAccount')
                        : lang.t('hasAccount'),
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13, color: const Color(0xFF6B7280)),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => setState(() {
                      _isLogin = !_isLogin;
                      _error = null;
                    }),
                    child: Text(
                      _isLogin ? lang.t('signUp') : lang.t('login'),
                      style: GoogleFonts.syne(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF3B82F6)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              GestureDetector(
                onTap: widget.onPrivacy,
                child: Text(lang.t('privacyPolicy'),
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF4B5563),
                        fontWeight: FontWeight.w500)),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final String hint;
  final bool obscure;
  final VoidCallback? onToggle;
  final TextInputType keyboard;

  const _Field({
    required this.controller,
    required this.icon,
    required this.hint,
    this.obscure = false,
    this.onToggle,
    this.keyboard = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? const Color(0xFF151520) : AppColors.lightSurface;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : const Color(0xFFE5E5EA);
    final textColor = isDark ? Colors.white : AppColors.lightText;
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        style: GoogleFonts.plusJakartaSans(color: textColor, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF6B7280), fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF6B7280), size: 20),
          suffixIcon: onToggle != null
              ? IconButton(
                  icon: Icon(
                    obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: const Color(0xFF6B7280),
                    size: 20,
                  ),
                  onPressed: onToggle,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
