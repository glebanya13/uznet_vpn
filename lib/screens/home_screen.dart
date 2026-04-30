import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/vpn_provider.dart' show VpnProvider, VpnStatus;
import '../providers/ip_geo_provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/vpn_map_view.dart';

String _statusBadgeLabel(VpnStatus s, LanguageProvider lang) {
  return switch (s) {
    VpnStatus.connected => lang.t('connected').toUpperCase(),
    VpnStatus.connecting => lang.t('connecting').toUpperCase(),
    VpnStatus.disconnecting => lang.t('disconnecting').toUpperCase(),
    VpnStatus.disconnected => lang.t('disconnected').toUpperCase(),
  };
}

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenLogs;

  const HomeScreen({
    super.key,
    required this.onOpenProfile,
    required this.onOpenSettings,
    required this.onOpenLogs,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  VpnProvider? _vpnSideEffectSubscription;
  (VpnStatus, String?)? _lastVpnGeoKey;

  static const TextStyle _connectLabelStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w900,
    color: Colors.white,
    letterSpacing: 2,
  );

  void _onVpnForHomeSideEffects() {
    if (!mounted) return;
    final vpn = context.read<VpnProvider>();
    final key = (vpn.status, vpn.activeVpnConfigSource);
    if (_lastVpnGeoKey != key) {
      _lastVpnGeoKey = key;
      scheduleMicrotask(() {
        if (!mounted) return;
        unawaited(
          context.read<IpGeoProvider>().sync(
                status: key.$1,
                configSource: key.$2,
              ),
        );
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final vpn = context.read<VpnProvider>();
    if (!identical(_vpnSideEffectSubscription, vpn)) {
      _vpnSideEffectSubscription?.removeListener(_onVpnForHomeSideEffects);
      _vpnSideEffectSubscription = vpn;
      _vpnSideEffectSubscription!.addListener(_onVpnForHomeSideEffects);
      _lastVpnGeoKey = null;
      _onVpnForHomeSideEffects();
    }
  }

  @override
  void dispose() {
    _vpnSideEffectSubscription?.removeListener(_onVpnForHomeSideEffects);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: _HomeVpnMapLayer(),
            ),
          ),
          Positioned.fill(
          child: SafeArea(
          child: LayoutBuilder(
          builder: (context, constraints) {
            final h = constraints.maxHeight;
            final btnOuter = h < 700 ? 190.0 : 220.0;
            final btnInner = h < 700 ? 162.0 : 190.0;
            final timerSize = h < 700 ? 38.0 : 48.0;
            final gap1 = h < 700 ? 4.0 : 8.0;
            final gap2 = h < 700 ? 6.0 : 12.0;
            final gap3 = h < 700 ? 16.0 : 32.0;

            return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: h < 700 ? 10 : 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HeaderBtn(
                        icon: Icons.person_outline_rounded,
                        onTap: widget.onOpenProfile),
                    Text(
                      lang.t('appName'),
                      style: GoogleFonts.syne(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    _HeaderBtn(
                        icon: Icons.settings_outlined,
                        onTap: widget.onOpenSettings),
                  ],
                ),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 20, bottom: 4),
                  child: _HeaderBtn(
                      icon: Icons.terminal_rounded, onTap: widget.onOpenLogs),
                ),
              ),

              SizedBox(height: gap1),
              Selector<VpnProvider, VpnStatus>(
                selector: (_, v) => v.status,
                builder: (context, status, __) {
                  return _StatusBadge(
                    status: status,
                    label: _statusBadgeLabel(status, lang),
                  );
                },
              ),
              SizedBox(height: gap2),
              Selector<VpnProvider, (VpnStatus, String)>(
                selector: (_, v) => (v.status, v.connectionTime),
                builder: (context, data, __) {
                  return Text(
                    data.$2,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: timerSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  );
                },
              ),

              SizedBox(height: gap3),
              Selector<VpnProvider, (VpnStatus, bool, bool)>(
                selector: (_, v) =>
                    (v.status, v.isConnected, v.isConnecting),
                builder: (context, d, __) {
                  final status = d.$1;
                  final isConnected = d.$2;
                  final isConnecting = d.$3;
                  final isActive = isConnected || isConnecting;
                  final btnColor =
                      isConnected ? AppColors.success : AppColors.primary;
                  final vpn = context.read<VpnProvider>();
                  return RepaintBoundary(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: btnColor.withValues(alpha: 0.34),
                                  blurRadius: 26,
                                  spreadRadius: 2,
                                ),
                              ]
                            : const [],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: btnOuter,
                            height: btnOuter,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? const Color(0xFF1A1A2E)
                                  : const Color(0xFFE8E8ED),
                              border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF252540)
                                      : const Color(0xFFD0D0D8),
                                  width: 3),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              if (isConnected || isConnecting) {
                                vpn.disconnect();
                              } else {
                                vpn.connect();
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 380),
                              curve: Curves.easeOutCubic,
                              width: btnInner,
                              height: btnInner,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: isConnected
                                      ? [
                                          const Color(0xFF4ADE80),
                                          const Color(0xFF16A34A)
                                        ]
                                      : [
                                          const Color(0xFF60A5FA),
                                          const Color(0xFF2563EB)
                                        ],
                                  center: const Alignment(-0.3, -0.3),
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isConnecting)
                                      _SpinningRing()
                                    else
                                      const Icon(
                                        Icons.shield_outlined,
                                        size: 56,
                                        color: Colors.white,
                                      ),
                                    const SizedBox(height: 8),
                                    Text(
                                      isConnecting
                                          ? (status ==
                                                  VpnStatus.connecting
                                              ? lang
                                                  .t('connecting')
                                                  .toUpperCase()
                                              : lang
                                                  .t('disconnecting')
                                                  .toUpperCase())
                                          : (isConnected
                                              ? lang
                                                  .t('disconnect')
                                                  .toUpperCase()
                                              : lang
                                                  .t('connect')
                                                  .toUpperCase()),
                                      style: _connectLabelStyle,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const Spacer(),

              _HomeServerCard(tr: lang.t),

              const SizedBox(height: 16),

              Selector<VpnProvider, bool>(
                selector: (_, v) => v.isConnected,
                builder: (context, isConnected, __) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.arrow_downward_rounded,
                            iconColor: const Color(0xFF3B82F6),
                            label: lang.t('download').toUpperCase(),
                            value: isConnected ? '42.5 Mbps' : '0.0 Mbps',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.arrow_upward_rounded,
                            iconColor: const Color(0xFFF97316),
                            label: lang.t('upload').toUpperCase(),
                            value: isConnected ? '12.8 Mbps' : '0.0 Mbps',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
          },
          ),
          ),
          ),
        ],
      ),
    );
  }
}

class _HomeVpnMapLayer extends StatelessWidget {
  const _HomeVpnMapLayer();

  @override
  Widget build(BuildContext context) {
    return Selector<VpnProvider, VpnStatus>(
      selector: (_, v) => v.status,
      builder: (context, status, __) {
        return Selector<
            IpGeoProvider,
            (String countryCode, String name, double? lat, double? lng)>(
          selector: (_, ip) => (
            ip.countryCodeFor(status),
            ip.displayLabelFor(status, null),
            ip.latitudeFor(status),
            ip.longitudeFor(status),
          ),
          builder: (context, g, __) {
            return VpnMapView(
              status: status,
              serverCountry: g.$1,
              serverName: g.$2,
              geoLat: g.$3,
              geoLng: g.$4,
            );
          },
        );
      },
    );
  }
}

class _HomeServerCard extends StatelessWidget {
  final String Function(String) tr;

  const _HomeServerCard({required this.tr});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Selector<LanguageProvider, Locale>(
        selector: (_, l) => l.locale,
        builder: (context, _, __) {
          return Selector<VpnProvider, VpnStatus>(
            selector: (_, v) => v.status,
            builder: (context, status, __) {
              return Selector<
                  IpGeoProvider,
                  (
                    String flag,
                    String section,
                    String line,
                    String? ip,
                    String? err
                  )>(
                selector: (_, ip) {
                  final r = ip.geoResultFor(status);
                  final String? ipLine =
                      (r?.ip.isNotEmpty == true) ? r!.ip : null;
                  final String? errLine =
                      (r == null && ip.error != null) ? ip.error : null;
                  return (
                    ip.flagEmojiFor(status),
                    ip.cardSectionLabel(status, tr),
                    ip.displayLabelFor(status, tr),
                    ipLine,
                    errLine,
                  );
                },
                builder: (context, data, __) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 18),
                    decoration: BoxDecoration(
                      color: context.cardFill,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: context.cardBorderColor),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E2038)
                                : const Color(0xFFECECF0),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              data.$1,
                              style: const TextStyle(fontSize: 26),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.$2,
                                style: GoogleFonts.syne(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF6B7280),
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                data.$3,
                                style: GoogleFonts.syne(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                              if (data.$4 != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  data.$4!,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 11,
                                    color: const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                              if (data.$5 != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  data.$5!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: const Color(0xFF9CA3AF),
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeaderBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark
              ? const Color(0xFF1C1C28)
              : Colors.white.withValues(alpha: 0.92),
          border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.08)),
        ),
        child: Icon(
            icon,
            color: isDark ? Colors.white70 : Colors.black54,
            size: 20),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final VpnStatus status;
  final String label;
  const _StatusBadge({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final (Color dotColor, Color textColor) = switch (status) {
      VpnStatus.connected => (
          AppColors.success,
          AppColors.success,
        ),
      VpnStatus.connecting => (
          AppColors.primary,
          AppColors.primary,
        ),
      VpnStatus.disconnecting => (
          AppColors.primary,
          isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
        ),
      VpnStatus.disconnected => (
          const Color(0xFF6B7280),
          const Color(0xFF6B7280),
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1C1C28)
            : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.syne(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpinningRing extends StatefulWidget {
  @override
  State<_SpinningRing> createState() => _SpinningRingState();
}

class _SpinningRingState extends State<_SpinningRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: RotationTransition(
        turns: _c,
        child: CustomPaint(painter: _ArcPainter()),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      -pi / 2,
      pi * 1.4,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  const _StatCard(
      {required this.icon,
      required this.iconColor,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.cardFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.cardBorderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.syne(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF6B7280),
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.syne(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
