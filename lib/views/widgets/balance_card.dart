import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_localizations.dart';

class BalanceCard extends StatelessWidget {
  final double youGet;
  final double youPay;
  final int youGetCount;
  final int youPayCount;
  final AppLocalizations l10n;

  const BalanceCard({
    super.key,
    required this.youGet,
    required this.youPay,
    required this.youGetCount,
    required this.youPayCount,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final net = youGet - youPay;
    final isNetPositive = net >= 0;
    final netLabel = net == 0
        ? 'Settled / صاف'
        : isNetPositive
            ? 'In your favor / آپ کے حق میں'
            : 'You owe / آپ پر واجب';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                backgroundColor: AppColors.success,
                label: l10n.youGet,
                urduLabel: 'آپ کو ملنا ہے',
                amount: youGet,
                customersText: _customersText(youGetCount),
                icon: Icons.trending_up_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                backgroundColor: AppColors.danger,
                label: l10n.youPay,
                urduLabel: 'آپ کو دینا ہے',
                amount: youPay,
                customersText: _customersText(youPayCount),
                icon: Icons.trending_down_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.netBalance,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'خالص بیلنس',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Rs ${net.abs().toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: isNetPositive ? AppColors.primary : AppColors.danger,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      netLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isNetPositive
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: isNetPositive ? AppColors.primary : AppColors.danger,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required Color backgroundColor,
    required String label,
    required String urduLabel,
    required double amount,
    required String customersText,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 13, color: Colors.white),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            urduLabel,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Rs ${amount.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            customersText,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _customersText(int count) {
    if (l10n.isUrdu) {
      return '$count گاہک';
    }
    return '$count ${count == 1 ? 'customer' : 'customers'}';
  }
}
