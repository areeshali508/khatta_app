import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/auth_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';

class ReceiptScreen extends StatelessWidget {
  final Map<String, dynamic> transaction;
  final String customerName;
  final String customerPhone;

  const ReceiptScreen({
    super.key,
    required this.transaction,
    required this.customerName,
    required this.customerPhone,
  });

  String _buildWhatsAppMessage(String shopName, AppLocalizations l10n) {
    final isUdhaar = transaction['type'] == 'udhaar';
    final amount = _asDouble(transaction['amount']);
    final createdAt = _transactionDateTime();
    final extraDetail = _extraDetailText();
    final newBalanceValue = transaction['newBalance'];
    final newBalance =
        newBalanceValue == null ? null : _asDouble(newBalanceValue);
    final newBalanceText = newBalance == null
        ? ''
        : newBalance == 0
            ? 'نیا بیلنس: صاف ✓\n'
            : newBalance > 0
                ? 'نیا بیلنس: Rs ${newBalance.toStringAsFixed(0)} باقی\n'
                : 'نیا بیلنس: Rs ${newBalance.abs().toStringAsFixed(0)} پیشگی ادا\n';

    return '*$shopName - ${l10n.receipt}*\n\n'
        '*${isUdhaar ? 'ادھار محفوظ ہو گیا' : 'ادائیگی محفوظ ہو گئی'}*\n'
        'گاہک: $customerName\n'
        '${customerPhone.trim().isNotEmpty ? 'فون: $customerPhone\n' : ''}'
        'قسم: ${isUdhaar ? 'ادھار (کریڈٹ دیا گیا)' : 'ادائیگی (وصول ہوئی)'}\n'
        'رقم: ${isUdhaar ? '+' : '-'}Rs ${amount.toStringAsFixed(0)}\n'
        'تاریخ: ${DateFormat('dd/MM/yyyy').format(createdAt)}\n'
        'وقت: ${DateFormat('hh:mm a').format(createdAt).toLowerCase()}\n'
        '$newBalanceText'
        '${extraDetail.isNotEmpty ? 'تفصیل: $extraDetail\n' : ''}'
        '\n'
        'Khatta App کی طرف سے';
  }

  Future<void> _shareToWhatsApp(
    BuildContext context,
    String shopName,
    AppLocalizations l10n,
  ) async {
    final message = _buildWhatsAppMessage(shopName, l10n);
    final normalizedPhone = _normalizePhoneForWhatsApp(customerPhone);

    if (normalizedPhone.isNotEmpty) {
      final uri = Uri.https(
        'wa.me',
        '/$normalizedPhone',
        {'text': message},
      );
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {
        // fall through to Share
      }
    }

    await Share.share(message);
  }

  void _openCustomer(BuildContext context) {
    final customerId = transaction['customerId'];
    final resolvedCustomerId = customerId is num ? customerId.toInt() : 0;

    if (resolvedCustomerId > 0) {
      Navigator.pushReplacementNamed(
        context,
        AppRouter.customerDetail,
        arguments: {'customerId': resolvedCustomerId},
      );
      return;
    }

    _goHome(context);
  }

  void _goHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.home,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthController>();
    final isUdhaar = transaction['type'] == 'udhaar';
    final amount = _asDouble(transaction['amount']);
    final createdAt = _transactionDateTime();
    final extraDetail = _extraDetailText();
    final newBalanceValue = transaction['newBalance'];
    final newBalance =
        newBalanceValue == null ? null : _asDouble(newBalanceValue);
    final amountColor = isUdhaar ? AppColors.primary : AppColors.danger;
    final amountBackground = isUdhaar
        ? AppColors.primaryLight.withValues(alpha: 0.78)
        : AppColors.dangerLight;
    final balanceColor = newBalance == null
        ? AppColors.textPrimary
        : newBalance >= 0
            ? AppColors.primary
            : AppColors.danger;
    final customerInitial =
        customerName.trim().isNotEmpty ? customerName.trim()[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.85, end: 1),
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.primary,
                    size: 42,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _successTitle(isUdhaar),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Transaction saved successfully / لین دین کامیابی سے محفوظ ہو گیا',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isUdhaar
                                ? Icons.north_east_rounded
                                : Icons.south_east_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _typeHeader(isUdhaar),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _typeUrduHeader(isUdhaar),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text(
                                    customerInitial,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customerName,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      customerPhone.trim().isNotEmpty
                                          ? customerPhone
                                          : 'No phone number / فون نمبر موجود نہیں',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 22,
                            ),
                            decoration: BoxDecoration(
                              color: amountBackground,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Amount / رقم',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${isUdhaar ? '+' : '-'}Rs ${amount.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: amountColor,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _detailRow(
                            'Date / تاریخ',
                            DateFormat('EEE, dd MMM yyyy').format(createdAt),
                          ),
                          const SizedBox(height: 12),
                          _detailRow(
                            'Time / وقت',
                            DateFormat('hh:mm a').format(createdAt).toLowerCase(),
                          ),
                          if (extraDetail.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _detailRow('Detail / تفصیل', extraDetail),
                          ],
                          if (newBalance != null) ...[
                            const SizedBox(height: 12),
                            _detailRow(
                              'New Balance / نیا بیلنس',
                              newBalance == 0
                                  ? 'Rs 0 — Cleared ✓'
                                  : newBalance > 0
                                      ? 'Rs ${newBalance.toStringAsFixed(0)} still owed'
                                      : 'Rs ${newBalance.abs().toStringAsFixed(0)} overpaid',
                              valueColor: balanceColor,
                              valueBold: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _primaryButton(
                label: l10n.shareWhatsapp,
                icon: Icons.share_outlined,
                onTap: () => _shareToWhatsApp(context, auth.shopName, l10n),
              ),
              const SizedBox(height: 14),
              _secondaryButton(
                label: 'View Customer',
                onTap: () => _openCustomer(context),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => _goHome(context),
                child: const Text(
                  'Go to Home',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    Color? valueColor,
    bool valueBold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14,
              fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF12C95A),
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: Icon(icon, color: Colors.white, size: 20),
        label: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  String _successTitle(bool isUdhaar) {
    return isUdhaar ? 'Udhaar Saved!' : 'Payment Saved!';
  }

  String _typeHeader(bool isUdhaar) {
    return isUdhaar ? 'Udhaar (Credit Given)' : 'Payment (Received)';
  }

  String _typeUrduHeader(bool isUdhaar) {
    return isUdhaar ? 'ادھار درج ہو گیا' : 'ادائیگی درج ہو گئی';
  }

  DateTime _transactionDateTime() {
    final value = transaction['createdAt'];

    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }

    return DateTime.now();
  }

  double _asDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  double? _asNullableDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString());
  }

  String _extraDetailText() {
    final notes = transaction['notes']?.toString().trim() ?? '';
    if (notes.isNotEmpty) {
      return notes;
    }

    final product = transaction['productName']?.toString().trim() ?? '';
    final quantity = _asNullableDouble(transaction['quantity']);
    if (product.isEmpty) {
      return '';
    }
    if (quantity == null) {
      return product;
    }

    final formattedQuantity =
        quantity % 1 == 0 ? quantity.toStringAsFixed(0) : quantity.toStringAsFixed(2);
    return '$product - $formattedQuantity';
  }

  String _normalizePhoneForWhatsApp(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');

    if (digits.isEmpty) {
      return '';
    }
    if (digits.startsWith('92')) {
      return digits;
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return '92${digits.substring(1)}';
    }
    if (digits.length == 10 && digits.startsWith('3')) {
      return '92$digits';
    }

    return digits;
  }
}
