import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/world_map_background.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final VoidCallback onBack;
  const PrivacyPolicyScreen({super.key, required this.onBack});

  static const _policyKeys = [
    ('policyCollectTitle', 'policyCollectBody'),
    ('policyNologTitle', 'policyNologBody'),
    ('policySecureTitle', 'policySecureBody'),
    ('policyThirdTitle', 'policyThirdBody'),
    ('policyContactTitle', 'policyContactBody'),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDark = context.isDark;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final col = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              _BackBtn(onTap: onBack),
              const SizedBox(width: 16),
              Text(
                lang.t('privacyPolicy'),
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
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F1A30),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          size: 44,
                          color: Color(0xFF3B82F6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        lang.t('privacyMatters'),
                        style: GoogleFonts.syne(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        lang.t('privacyUpdated'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: context.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    ..._policyKeys.map(
                      (k) => _PolicySection(
                        title: lang.t(k.$1),
                        body: lang.t(k.$2),
                      ),
                    ),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: bg,
      body: isDark
          ? WorldMapBackground(child: SafeArea(child: col))
          : SafeArea(child: col),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.syne(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: context.textSecondary,
              height: 1.6,
            ),
          ),
        ],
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
