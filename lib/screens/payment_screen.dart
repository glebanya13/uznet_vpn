import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';

class PaymentScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onSuccess;

  const PaymentScreen({
    super.key,
    required this.onBack,
    required this.onSuccess,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _selectedMethod = 0;

  static const _methods = [
    _PaymentMethod('Payme', Color(0xFF33CCCC)),
    _PaymentMethod('Click', Color(0xFF00AEEF)),
    _PaymentMethod('Uzum Bank', Color(0xFF7000FF)),
    _PaymentMethod('Visa / MC', Color(0xFF1E3A8A)),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isDark = context.isDark;
    final gradientColors = isDark
        ? const [Color(0xFF0F1A30), Color(0xFF0A0A0A)]
        : const [AppColors.lightSurface, AppColors.lightBg];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(
                    children: [
                      _BackBtn(onTap: widget.onBack),
                      const SizedBox(width: 16),
                      Text(
                        lang.t('paymentMethod'),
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
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: context.cardFill,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: context.cardBorderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.t('orderSummary').toUpperCase(),
                              style: GoogleFonts.syne(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: context.textSecondary,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _OrderRow(
                                lang.t('paymentOrderProduct'),
                                lang.t('paymentOrderPlan')),
                            const SizedBox(height: 10),
                            Divider(
                                color: isDark
                                    ? const Color(0xFF1F2937)
                                    : const Color(0xFFE5E5EA),
                                height: 1),
                            const SizedBox(height: 10),
                            _OrderRow(lang.t('paymentTotal'),
                                lang.t('paymentTotalValue'),
                                highlight: true),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      Text(
                        lang.t('selectPaymentMethod'),
                        style: GoogleFonts.syne(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: context.textSecondary,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),

                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.4,
                        children: List.generate(_methods.length, (i) {
                          final m = _methods[i];
                          final isSelected = _selectedMethod == i;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedMethod = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF3B82F6)
                                        .withValues(alpha: 0.1)
                                    : context.cardFill,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF3B82F6)
                                          .withValues(alpha: 0.5)
                                      : context.cardBorderColor,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: m.color,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Icon(
                                      Icons.credit_card_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    m.name,
                                    style: GoogleFonts.syne(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 28),

                      GestureDetector(
                        onTap: widget.onSuccess,
                        child: Container(
                          width: double.infinity,
                          height: 58,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2563EB)
                                    .withValues(alpha: 0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                lang.t('payNow'),
                                style: GoogleFonts.syne(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.lock_rounded,
                                  color: Colors.white, size: 18),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _OrderRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: highlight ? context.textPrimary : context.textSecondary,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.syne(
            fontSize: highlight ? 16 : 13,
            fontWeight: FontWeight.w700,
            color: highlight
                ? const Color(0xFF3B82F6)
                : context.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethod {
  final String name;
  final Color color;
  const _PaymentMethod(this.name, this.color);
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
