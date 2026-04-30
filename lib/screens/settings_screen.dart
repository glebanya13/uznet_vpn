import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/world_map_background.dart';

class SettingsScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onPrivacy;
  final VoidCallback onLogs;

  const SettingsScreen({
    super.key,
    required this.onBack,
    required this.onPrivacy,
    required this.onLogs,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final lang = context.watch<LanguageProvider>();
    final isDark = context.isDark;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    final content = SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                _BackBtn(onTap: onBack),
                const SizedBox(width: 16),
                Text(
                  lang.t('settings'),
                  style: GoogleFonts.syne(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
              children: [
                _SectionLabel(lang.t('appearance').toUpperCase(),
                    color: context.textSecondary),
                const SizedBox(height: 10),
                _DarkModeToggle(theme: theme, lang: lang),

                const SizedBox(height: 28),

                _SectionLabel(lang.t('security').toUpperCase(),
                    color: context.textSecondary),
                const SizedBox(height: 10),
                _SettingsRow(
                  icon: Icons.terminal_rounded,
                  iconColor: const Color(0xFF22C55E),
                  label: lang.t('xrayCoreLogs'),
                  onTap: onLogs,
                ),

                const SizedBox(height: 28),

                _SectionLabel(lang.t('language').toUpperCase(),
                    color: context.textSecondary),
                const SizedBox(height: 10),
                _LanguageSelector(lang: lang),

                const SizedBox(height: 28),

                _SectionLabel(lang.t('about').toUpperCase(),
                    color: context.textSecondary),
                const SizedBox(height: 10),
                _SettingsRow(
                  icon: Icons.article_outlined,
                  iconColor: const Color(0xFF3B82F6),
                  label: lang.t('privacyPolicy'),
                  onTap: onPrivacy,
                ),
                const SizedBox(height: 10),
                _SettingsRow(
                  icon: Icons.shield_outlined,
                  iconColor: const Color(0xFF22C55E),
                  label: lang.t('termsOfService'),
                ),
                const SizedBox(height: 10),
                _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  iconColor: const Color(0xFF6B7280),
                  label: lang.t('appVersion'),
                  trailing: Text(
                    '1.0.4 (${lang.t('build')} 42)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: context.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: bg,
      body: isDark
          ? WorldMapBackground(child: content)
          : content,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionLabel(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.syne(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 1.6,
      ),
    );
  }
}

class _DarkModeToggle extends StatelessWidget {
  final ThemeProvider theme;
  final LanguageProvider lang;
  const _DarkModeToggle({required this.theme, required this.lang});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: theme.toggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: context.cardFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.isDark
                    ? const Color(0xFF0F1228)
                    : const Color(0xFFE8E8ED),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                theme.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: theme.isDark
                    ? const Color(0xFF60A5FA)
                    : const Color(0xFFF97316),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                theme.isDark ? lang.t('darkMode') : lang.t('lightMode'),
                style: GoogleFonts.syne(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 48,
              height: 27,
              decoration: BoxDecoration(
                color: theme.isDark
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF374151),
                borderRadius: BorderRadius.circular(14),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: theme.isDark
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: 21,
                  height: 21,
                  margin: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final LanguageProvider lang;
  const _LanguageSelector({required this.lang});

  @override
  Widget build(BuildContext context) {
    const langs = [
      ('en', 'EN', 'English'),
      ('ru', 'RU', 'Русский'),
      ('uz', 'UZ', "O'zbek"),
    ];
    return Row(
      children: langs.map((l) {
        final isSelected = lang.lang == l.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => lang.setLang(l.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: l.$1 != 'uz' ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF2563EB)
                    : context.cardFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF3B82F6)
                      : context.cardBorderColor,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    l.$2,
                    style: GoogleFonts.syne(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.$3,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.85)
                          : context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: context.cardFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.syne(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right_rounded,
                    color: context.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _BackBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _BackBtn({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
    );
  }
}
