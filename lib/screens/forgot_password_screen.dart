import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback onBack;
  const ForgotPasswordScreen({super.key, required this.onBack});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _step = 0;
  final _codeControllers = List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    for (final c in _codeControllers) {
      c.dispose();
    }
    super.dispose();
  }

  ({String title, String subtitle}) _stepMeta(int i, LanguageProvider lang) {
    return switch (i) {
      0 => (
          title: lang.t('resetPassword'),
          subtitle: lang.t('forgotStep0Sub'),
        ),
      1 => (
          title: lang.t('enterCode'),
          subtitle: lang.t('forgotStep1Sub'),
        ),
      2 => (
          title: lang.t('newPassword'),
          subtitle: lang.t('forgotStep2Sub'),
        ),
      3 => (
          title: lang.t('doneTitle'),
          subtitle: lang.t('doneSubtitle'),
        ),
      _ => (title: '', subtitle: ''),
    };
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final step = _stepMeta(_step, lang);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              GestureDetector(
                onTap: _step > 0 ? () => setState(() => _step--) : widget.onBack,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.navPillFill,
                    border: Border.all(color: context.navPillBorderColor),
                  ),
                  child: Icon(Icons.chevron_left_rounded,
                      color: context.textPrimary, size: 22),
                ),
              ),

              const SizedBox(height: 40),

              if (_step < 3) ...[
                Row(
                  children: List.generate(3, (i) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: i == _step ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: i <= _step
                            ? const Color(0xFF3B82F6)
                            : (context.isDark
                                ? const Color(0xFF374151)
                                : const Color(0xFFD1D1D6)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
              ],

              Text(
                step.title,
                style: GoogleFonts.syne(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                step.subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: context.textSecondary,
                ),
              ),

              const SizedBox(height: 40),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildStep(context, lang),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, LanguageProvider lang) {
    switch (_step) {
      case 0:
        return Column(
          key: const ValueKey(0),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DarkInput(
              icon: Icons.mail_outline_rounded,
              hint: lang.t('emailHintShort'),
            ),
            const SizedBox(height: 24),
            _BlueButton(
              label: lang.t('sendCode'),
              icon: Icons.send_rounded,
              onTap: () => setState(() => _step = 1),
            ),
          ],
        );

      case 1:
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cellFill =
            isDark ? const Color(0xFF151520) : AppColors.lightSurface;
        final cellBorder = isDark
            ? Colors.white.withValues(alpha: 0.07)
            : const Color(0xFFE5E5EA);
        final digitColor = isDark ? Colors.white : AppColors.lightText;
        return Column(
          key: const ValueKey(1),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) {
                return SizedBox(
                  width: 44,
                  height: 54,
                  child: TextField(
                    controller: _codeControllers[i],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    style: GoogleFonts.syne(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: digitColor,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: cellFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: cellBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: cellBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFF3B82F6),
                          width: 1.5,
                        ),
                      ),
                    ),
                    onChanged: (v) {
                      if (v.isNotEmpty && i < 5) {
                        FocusScope.of(context).nextFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            _BlueButton(
              label: lang.t('verify'),
              onTap: () => setState(() => _step = 2),
            ),
          ],
        );

      case 2:
        return Column(
          key: const ValueKey(2),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DarkInput(
              icon: Icons.lock_outline_rounded,
              hint: lang.t('newPassword'),
              obscure: true,
            ),
            const SizedBox(height: 14),
            _DarkInput(
              icon: Icons.lock_reset_rounded,
              hint: lang.t('confirmPassword'),
              obscure: true,
            ),
            const SizedBox(height: 24),
            _BlueButton(
              label: lang.t('setPassword'),
              icon: Icons.check_rounded,
              onTap: () => setState(() => _step = 3),
            ),
          ],
        );

      case 3:
        return Column(
          key: const ValueKey(3),
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 56,
                  color: Color(0xFF22C55E),
                ),
              ),
            ),
            const SizedBox(height: 32),
            _BlueButton(
              label: lang.t('backToLogin'),
              icon: Icons.arrow_back_rounded,
              onTap: widget.onBack,
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

class _DarkInput extends StatelessWidget {
  final IconData icon;
  final String hint;
  final bool obscure;

  const _DarkInput({
    required this.icon,
    required this.hint,
    this.obscure = false,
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
        obscureText: obscure,
        style: GoogleFonts.plusJakartaSans(color: textColor, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF6B7280), fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF6B7280), size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

class _BlueButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _BlueButton({required this.label, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF2563EB),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2563EB).withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.syne(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, color: Colors.white, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}
