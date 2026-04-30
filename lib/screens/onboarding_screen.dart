import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const OnboardingScreen({super.key, required this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  int _step = 0;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideIn;
  late Animation<double> _fadeIn;

  List<_Step> _stepsFor(LanguageProvider lang) => [
        _Step(
          icon: Icons.shield_outlined,
          iconColor: const Color(0xFF3B82F6),
          bg: const Color(0xFF0F1A30),
          title: lang.t('secure'),
          desc: lang.t('secureDesc'),
        ),
        _Step(
          icon: Icons.bolt_rounded,
          iconColor: const Color(0xFFF97316),
          bg: const Color(0xFF2A1A0A),
          title: lang.t('fast'),
          desc: lang.t('fastDesc'),
        ),
        _Step(
          icon: Icons.lock_outline_rounded,
          iconColor: const Color(0xFF22C55E),
          bg: const Color(0xFF0A2018),
          title: lang.t('private'),
          desc: lang.t('privateDesc'),
        ),
      ];

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 380));
    _slideIn = Tween<Offset>(
      begin: const Offset(0.15, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _fadeIn =
        CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut);
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  void _next() {
    final stepsCount = _stepsFor(context.read<LanguageProvider>()).length;
    if (_step < stepsCount - 1) {
      _slideCtrl.reverse().then((_) {
        setState(() => _step++);
        _slideCtrl.forward();
      });
    } else {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final steps = _stepsFor(lang);
    final s = steps[_step];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),

            SlideTransition(
              position: _slideIn,
              child: FadeTransition(
                opacity: _fadeIn,
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: s.bg,
                        borderRadius: BorderRadius.circular(36),
                      ),
                      child: Icon(s.icon, size: 58, color: s.iconColor),
                    ),
                    const SizedBox(height: 48),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        s.title,
                        style: GoogleFonts.syne(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 48),
                      child: Text(
                        s.desc,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          color: context.textSecondary,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(flex: 3),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(steps.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _step ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _step
                        ? const Color(0xFF3B82F6)
                        : (context.isDark
                            ? const Color(0xFF374151)
                            : const Color(0xFFD1D1D6)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),

            const SizedBox(height: 32),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GestureDetector(
                onTap: _next,
                child: Container(
                  width: double.infinity,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _step == steps.length - 1
                            ? lang.t('getStarted')
                            : lang.t('next'),
                        style: GoogleFonts.syne(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded,
                          color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

class _Step {
  final IconData icon;
  final Color iconColor;
  final Color bg;
  final String title;
  final String desc;
  const _Step(
      {required this.icon,
      required this.iconColor,
      required this.bg,
      required this.title,
      required this.desc});
}
