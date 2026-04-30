import 'dart:async';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgCtrl;
  late AnimationController _shimmerCtrl;
  late AnimationController _logoCtrl;
  late AnimationController _glow1Ctrl;
  late AnimationController _glow2Ctrl;
  late AnimationController _loadingCtrl;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _glow1Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _glow2Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);

    _loadingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut),
    );

    Timer(const Duration(milliseconds: 3500), widget.onFinish);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _shimmerCtrl.dispose();
    _logoCtrl.dispose();
    _glow1Ctrl.dispose();
    _glow2Ctrl.dispose();
    _loadingCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _bgCtrl, _shimmerCtrl, _logoCtrl, _glow1Ctrl, _glow2Ctrl, _loadingCtrl
        ]),
        builder: (context, _) {
          final bgT = _bgCtrl.value;
          final color1 = Color.lerp(
            const Color(0xFF01122b), const Color(0xFF032f70), bgT)!;
          final color2 = Color.lerp(
            const Color(0xFF005b7f), const Color(0xFF00c9a7), bgT)!;

          return Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color1, const Color(0xFF032f70), color2, const Color(0xFF00e5ff)],
                    stops: const [0, 0.35, 0.65, 1.0],
                  ),
                ),
              ),

              Positioned(
                top: MediaQuery.of(context).size.height * 0.15,
                left: -50,
                child: Opacity(
                  opacity: 0.3 + _glow1Ctrl.value * 0.2,
                  child: Transform.scale(
                    scale: 1.0 + _glow1Ctrl.value * 0.2,
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF00e5ff).withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.15,
                left: -50,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00e5ff)
                            .withValues(alpha: 0.15 + _glow1Ctrl.value * 0.1),
                        blurRadius: 120,
                        spreadRadius: 60,
                      )
                    ],
                  ),
                ),
              ),

              Positioned(
                bottom: MediaQuery.of(context).size.height * 0.15,
                right: -50,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00c9a7)
                            .withValues(alpha: 0.15 + _glow2Ctrl.value * 0.1),
                        blurRadius: 120,
                        spreadRadius: 60,
                      )
                    ],
                  ),
                ),
              ),

              Positioned(
                left: -200 + _shimmerCtrl.value * (MediaQuery.of(context).size.width + 400),
                top: 0,
                bottom: 0,
                width: 150,
                child: Transform(
                  transform: Matrix4.skewX(-0.3),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.08),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Center(
                child: ScaleTransition(
                  scale: _logoScale,
                  child: FadeTransition(
                    opacity: _logoOpacity,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00e5ff).withValues(alpha: 0.4),
                                blurRadius: 60,
                                spreadRadius: 10,
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            size: 140,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFF00e5ff), Color(0xFF00c9a7)],
                          ).createShader(bounds),
                          child: const Text(
                            'UzNet VPN',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 64,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 64,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Stack(
                        children: [
                          AnimatedBuilder(
                            animation: _loadingCtrl,
                            builder: (_, __) => Positioned(
                              left: -32 + _loadingCtrl.value * 64,
                              top: 0,
                              bottom: 0,
                              width: 32,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xFF00c9a7), Color(0xFF00e5ff)],
                                  ),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
