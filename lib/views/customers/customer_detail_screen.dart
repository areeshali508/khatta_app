import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/customer_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/database/app_database.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';

class CustomerDetailScreen extends StatefulWidget {
  final int customerId;
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  Customer? _customer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = context.read<AppDatabase>();
    final txCtrl = context.read<TransactionController>();
    final customer = await db.customerDao.getCustomerById(widget.customerId);
    await txCtrl.loadTransactions(widget.customerId);
    if (mounted) {
      setState(() {
        _customer = customer;
        _isLoading = false;
      });
    }
  }

  void _showSnack(
    String message, {
    Color backgroundColor = AppColors.textPrimary,
  }) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  Future<void> _callCustomer() async {
    final rawPhone = _customer?.phone?.trim() ?? '';
    final phone = rawPhone.replaceAll(RegExp(r'\s+'), '');
    if (phone.isEmpty) {
      _showSnack(
        'No phone number available / فون نمبر موجود نہیں',
        backgroundColor: AppColors.danger,
      );
      return;
    }

    final uri = Uri.parse('tel:$phone');
    try {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      _showSnack(
        'Unable to open dialer / کال نہیں کھل سکی',
        backgroundColor: AppColors.danger,
      );
    }
  }

  Future<void> _messageCustomer() async {
    final customer = _customer;
    if (customer == null) {
      return;
    }

    final phone = customer.phone?.trim() ?? '';
    if (phone.isEmpty) {
      _showSnack(
        'No phone number available / فون نمبر موجود نہیں',
        backgroundColor: AppColors.danger,
      );
      return;
    }

    final normalizedPhone = _normalizePhoneForWhatsApp(phone);
    if (normalizedPhone.isEmpty) {
      _showSnack(
        'Invalid phone number for WhatsApp / واٹس ایپ کے لیے فون نمبر درست نہیں',
        backgroundColor: AppColors.danger,
      );
      return;
    }

    final whatsappUri = Uri.https(
      'wa.me',
      '/$normalizedPhone',
      {'text': _whatsAppMessage(customer)},
    );

    try {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      _showSnack(
        'Unable to open WhatsApp / واٹس ایپ نہیں کھل سکا',
        backgroundColor: AppColors.danger,
      );
    }
  }

  Future<void> _editCustomer() async {
    final customer = _customer;
    if (customer == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditCustomerSheet(
        customer: customer,
        onSaved: () async {
          await _loadData();
          _showSnack(
            'Customer updated / گاہک اپڈیٹ ہو گیا',
            backgroundColor: AppColors.success,
          );
        },
      ),
    );
  }

  Future<void> _deleteCustomer() async {
    final customer = _customer;
    if (customer == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Delete customer / گاہک حذف کریں'),
              content: Text(
                'Delete ${customer.name}? Existing transaction history may prevent deletion. / ${customer.name} کو حذف کریں؟ اگر لین دین موجود ہے تو حذف نہیں ہوگا۔',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel / منسوخ'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text(
                    'Delete / حذف کریں',
                    style: TextStyle(color: AppColors.danger),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!confirmed || !mounted) {
      return;
    }

    try {
      final auth = context.read<AuthController>();
      if (auth.shopId != null) {
        await context.read<CustomerController>().deleteCustomer(
              customer.id,
              auth.shopId!,
            );
      } else {
        final db = context.read<AppDatabase>();
        await db.transaction(() async {
          await db.reminderDao.deleteRemindersByCustomer(customer.id);
          await db.transactionDao.deleteTransactionsByCustomer(customer.id);
          await db.customerDao.deleteCustomer(customer.id);
        });
      }

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (_) {
      _showSnack(
        'Unable to delete this customer / اس گاہک کو حذف نہیں کیا جا سکا',
        backgroundColor: AppColors.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final txCtrl = context.watch<TransactionController>();

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_customer == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('Customer not found / گاہک نہیں ملا'),
        ),
      );
    }

    final balance = _customer!.balance;
    final isPositive = balance > 0;
    final isZero = balance == 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        scrolledUnderElevation: 0,
        title: Text(
          _customer!.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: '${l10n.edit} / ترمیم',
            onPressed: _editCustomer,
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.danger,
            ),
            tooltip: '${l10n.delete} / حذف کریں',
            onPressed: _deleteCustomer,
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: AppColors.divider,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  children: [
                    _buildCustomerIntroCard(txCtrl.transactions.length),
                    const SizedBox(height: 16),
                    _buildOverviewCard(balance, isPositive, isZero),
                    const SizedBox(height: 16),
                    _buildActionButtons(context),
                    const SizedBox(height: 22),
                    _buildHistoryHeader(txCtrl.transactions.length, l10n),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            _buildTransactionList(txCtrl, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerIntroCard(int transactionCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                _customer!.name.isNotEmpty
                    ? _customer!.name[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _customer!.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  (_customer!.phone?.trim().isNotEmpty ?? false)
                      ? _customer!.phone!.trim()
                      : 'No phone number / فون نمبر موجود نہیں',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_transactionCountLabel(transactionCount)} / لین دین',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildIconAction(
            icon: Icons.call_outlined,
            onTap: _callCustomer,
          ),
          const SizedBox(width: 10),
          _buildIconAction(
            onTap: _messageCustomer,
            backgroundColor: Colors.white,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_rounded,
                    color: Color(0xFF25D366),
                    size: 22,
                  ),
                  Positioned(
                    top: 6,
                    child: Icon(
                      Icons.phone_rounded,
                      color: Colors.white,
                      size: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(double balance, bool isPositive, bool isZero) {
    final gradient = isZero
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF94A3B8), Color(0xFF64748B)],
          )
        : isPositive
            ? AppColors.primaryGradient
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF6B6B), AppColors.danger],
              );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value.clamp(0, 1),
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: (isZero
                      ? AppColors.textSecondary
                      : isPositive
                          ? AppColors.primary
                          : AppColors.danger)
                  .withValues(alpha: 0.20),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -18,
              right: -8,
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _balanceTitle(isPositive, isZero),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _balanceUrduTitle(isPositive, isZero),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Rs ${balance.abs().toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _balanceSubtitle(isPositive, isZero),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            label: 'Add Udhaar',
            urdu: 'ادھار شامل کریں',
            color: AppColors.primary,
            icon: Icons.add_rounded,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRouter.addTransaction,
                arguments: {
                  'customerId': _customer!.id,
                  'type': 'udhaar',
                },
              ).then((_) => _loadData());
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            label: 'Add Payment',
            urdu: 'ادائیگی شامل کریں',
            color: AppColors.danger,
            icon: Icons.remove_rounded,
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRouter.addTransaction,
                arguments: {
                  'customerId': _customer!.id,
                  'type': 'payment',
                },
              ).then((_) => _loadData());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryHeader(int count, AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.transactionHistory,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'لین دین کی تاریخ',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _entryLabel(count),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const Text(
                'اندراج',
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList(TransactionController txCtrl, AppLocalizations l10n) {
    if (txCtrl.isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (txCtrl.transactions.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 56,
                  color: AppColors.textHint,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.noTransactions,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'No transaction added yet / ابھی کوئی لین دین شامل نہیں ہوا',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (ctx, i) {
            final tx = txCtrl.transactions[i];
            return _buildTransactionCard(tx);
          },
          childCount: txCtrl.transactions.length,
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Transaction tx) {
    final isUdhaar = tx.type == 'udhaar';
    final accentColor = isUdhaar ? AppColors.primary : AppColors.danger;
    final backgroundColor = isUdhaar ? AppColors.primaryLight : AppColors.dangerLight;
    final noteText = _transactionNote(tx);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUdhaar ? Icons.north_east_rounded : Icons.south_east_rounded,
              color: accentColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _transactionTitle(isUdhaar),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('dd MMM yyyy · HH:mm').format(tx.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (noteText.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '"$noteText"',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isUdhaar ? '+' : '-'}Rs ${tx.amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required String urdu,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  urdu,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconAction({
    IconData icon = Icons.help_outline_rounded,
    Widget? child,
    required VoidCallback onTap,
    Color iconColor = AppColors.textSecondary,
    Color backgroundColor = AppColors.surfaceLight,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: child ?? Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }

  String _balanceTitle(bool isPositive, bool isZero) {
    if (isZero) {
      return 'Settled';
    }
    return isPositive ? 'You will Get' : 'You will Pay';
  }

  String _balanceUrduTitle(bool isPositive, bool isZero) {
    if (isZero) {
      return 'صاف حساب';
    }
    return isPositive ? 'آپ کو ملنا ہے' : 'آپ کو دینا ہے';
  }

  String _balanceSubtitle(bool isPositive, bool isZero) {
    if (isZero) {
      return 'No payment is pending / کوئی رقم باقی نہیں';
    }
    if (isPositive) {
      return '${_customer!.name} owes you / ${_customer!.name} آپ کے مقروض ہیں';
    }
    return 'You owe ${_customer!.name} / آپ کو ${_customer!.name} کو دینا ہے';
  }

  String _transactionCountLabel(int count) {
    return '$count ${count == 1 ? 'transaction' : 'transactions'}';
  }

  String _entryLabel(int count) {
    return '$count ${count == 1 ? 'entry' : 'entries'}';
  }

  String _transactionTitle(bool isUdhaar) {
    return isUdhaar ? 'Credit Given / ادھار دیا' : 'Payment Received / ادائیگی وصول';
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

  String _whatsAppMessage(Customer customer) {
    if (customer.balance > 0) {
      return 'Salam ${customer.name}, aap par Rs ${customer.balance.abs().toStringAsFixed(0)} baki hain.';
    }
    if (customer.balance < 0) {
      return 'Salam ${customer.name}, Rs ${customer.balance.abs().toStringAsFixed(0)} aap ko dene hain.';
    }
    return 'Salam ${customer.name}, aap ka khata clear hai.';
  }

  String _transactionNote(Transaction tx) {
    if (tx.notes != null && tx.notes!.trim().isNotEmpty) {
      return tx.notes!.trim();
    }
    if (tx.productName != null && tx.productName!.trim().isNotEmpty) {
      if (tx.quantity != null) {
        return '${tx.productName!.trim()} - ${tx.quantity!.toStringAsFixed(tx.quantity! % 1 == 0 ? 0 : 2)}';
      }
      return tx.productName!.trim();
    }
    return '';
  }
}

// ---------------------------------------------------------------------------
// Proper StatefulWidget so controllers are tied to widget lifecycle,
// preventing "used after dispose" from MediaQuery-triggered rebuilds.
// ---------------------------------------------------------------------------
class _EditCustomerSheet extends StatefulWidget {
  final Customer customer;
  final VoidCallback onSaved;

  const _EditCustomerSheet({
    required this.customer,
    required this.onSaved,
  });

  @override
  State<_EditCustomerSheet> createState() => _EditCustomerSheetState();
}

class _EditCustomerSheetState extends State<_EditCustomerSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer.name);
    _phoneController = TextEditingController(text: widget.customer.phone ?? '');
    _addressController = TextEditingController(text: widget.customer.address ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final db = context.read<AppDatabase>();
    await db.customerDao.updateCustomer(
      CustomersCompanion(
        id: drift.Value(widget.customer.id),
        shopId: drift.Value(widget.customer.shopId),
        name: drift.Value(_nameController.text.trim()),
        phone: drift.Value(
          _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        ),
        address: drift.Value(
          _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        ),
        avatarPath: drift.Value(widget.customer.avatarPath),
        balance: drift.Value(widget.customer.balance),
        isActive: drift.Value(widget.customer.isActive),
        createdAt: drift.Value(widget.customer.createdAt),
        updatedAt: drift.Value(DateTime.now()),
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16, 24, 16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Edit Customer',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'گاہک کی ترمیم',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Name / نام',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Ali Ahmad',
                      prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.textHint),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Name is required / نام درج کریں' : null,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Phone / فون',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '03xxxxxxxxx',
                      prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textHint),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Address / پتہ',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      hintText: 'Street, area',
                      prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.textHint),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Save / محفوظ کریں'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
