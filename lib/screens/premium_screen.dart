import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/world_map_background.dart';

class PremiumScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onPayment;

  const PremiumScreen({
    super.key,
    required this.onBack,
    required this.onPayment,
  });

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  bool _isYearly = true;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDark = context.isDark;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final col = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              _BackBtn(onTap: widget.onBack),
              const SizedBox(width: 16),
              Text(
                lang.t('premium'),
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
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2010),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          size: 46,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        lang.t('unlockFullPower'),
                        style: GoogleFonts.syne(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        lang.t('premiumSubtitle'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: context.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 32),

                    ...[
                      (Icons.wifi_rounded, const Color(0xFF3B82F6),
                          lang.t('premiumFeature1')),
                      (Icons.public_rounded, const Color(0xFF22C55E),
                          lang.t('premiumFeature2')),
                      (Icons.bolt_rounded, const Color(0xFFF97316),
                          lang.t('premiumFeature3')),
                      (Icons.block_rounded, const Color(0xFF8B5CF6),
                          lang.t('premiumFeature4')),
                    ].map((f) =>
                        _FeatureItem(icon: f.$1, color: f.$2, label: f.$3)),

                    const SizedBox(height: 28),

                    Row(
                      children: [
                        Expanded(
                          child: _PlanCard(
                            title: lang.t('monthlyPlan'),
                            price: '\$4.99',
                            period: lang.t('perMonth'),
                            isSelected: !_isYearly,
                            onTap: () => setState(() => _isYearly = false),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _PlanCard(
                            title: lang.t('yearlyPlan'),
                            price: '\$2.99',
                            period: lang.t('perMonth'),
                            isSelected: _isYearly,
                            badge: lang.t('popular').toUpperCase(),
                            onTap: () => setState(() => _isYearly = true),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    GestureDetector(
                      onTap: widget.onPayment,
                      child: Container(
                        width: double.infinity,
                        height: 58,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF59E0B), Color(0xFFFF6B00)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              lang.t('upgradeNow'),
                              style: GoogleFonts.syne(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.star_rounded,
                                color: Colors.white, size: 18),
                          ],
                        ),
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

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _FeatureItem({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.cardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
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
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF22C55E), size: 20),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final bool isSelected;
  final String? badge;
  final VoidCallback onTap;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.period,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
              : context.cardFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF3B82F6).withValues(alpha: 0.5)
                : context.cardBorderColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (badge != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge!,
                  style: GoogleFonts.syne(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: context.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: GoogleFonts.syne(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
              ),
            ),
            Text(
              period,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: context.textSecondary,
              ),
            ),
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
