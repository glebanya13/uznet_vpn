import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/world_map_background.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onPremium;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.onBack,
    required this.onPremium,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    final displayName = (auth.name?.isNotEmpty == true)
        ? auth.name!
        : lang.t('guestUser');
    final displayEmail = auth.email ?? '';
    final isDark = context.isDark;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final ringBorder = Theme.of(context).scaffoldBackgroundColor;

    final column = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              _BackBtn(onTap: onBack),
              const SizedBox(width: 16),
              Text(
                lang.t('profile'),
                style: GoogleFonts.syne(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2340),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark ? Colors.white : Colors.black12,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 52,
                color: Color(0xFF3B82F6),
              ),
            ),
            Positioned(
              bottom: -6,
              right: -6,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  shape: BoxShape.circle,
                  border: Border.all(color: ringBorder, width: 3),
                ),
                child: const Icon(Icons.star_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Text(
          displayName,
          style: GoogleFonts.syne(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          displayEmail,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: context.textSecondary,
          ),
        ),

        const SizedBox(height: 32),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _ProfileItem(
                icon: Icons.star_outline_rounded,
                iconColor: const Color(0xFFF59E0B),
                bgColor: const Color(0xFF2A2010),
                title: lang.t('premium'),
                subtitle: lang.t('premiumUntil'),
                onTap: onPremium,
              ),
              const SizedBox(height: 12),
              _ProfileItem(
                icon: Icons.credit_card_rounded,
                iconColor: const Color(0xFF3B82F6),
                bgColor: const Color(0xFF0F1A30),
                title: lang.t('subscription'),
              ),
              const SizedBox(height: 12),
              _ProfileItem(
                icon: Icons.notifications_outlined,
                iconColor: const Color(0xFFF97316),
                bgColor: const Color(0xFF2A1A0A),
                title: lang.t('notifications'),
              ),
              const SizedBox(height: 12),
              _ProfileItem(
                icon: Icons.shield_outlined,
                iconColor: const Color(0xFF22C55E),
                bgColor: const Color(0xFF0A2018),
                title: lang.t('security'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),

        Container(
          color: isDark ? const Color(0xFF1A0A0A) : const Color(0xFFFFEBEE),
          child: SafeArea(
            top: false,
            child: GestureDetector(
              onTap: onLogout,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout_rounded,
                        color: Color(0xFFEF4444), size: 20),
                    const SizedBox(width: 10),
                    Text(
                      lang.t('logout'),
                      style: GoogleFonts.syne(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: bg,
      body: isDark
          ? WorldMapBackground(child: SafeArea(child: column))
          : SafeArea(child: column),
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

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _ProfileItem({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: context.cardFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.cardBorderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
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
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  ]
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: context.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
