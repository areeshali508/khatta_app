import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/reminder_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/database/app_database.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_localizations.dart';

class AddTransactionScreen extends StatefulWidget {
  final int customerId;
  final String type;
  final double? initialAmount;

  const AddTransactionScreen({
    super.key,
    required this.customerId,
    required this.type,
    this.initialAmount,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _productController = TextEditingController();
  final _quantityController = TextEditingController();
  String _type = 'udhaar';
  bool _isLoading = false;
  Customer? _customer;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _type = widget.type;
    if (widget.initialAmount != null) {
      _amountController.text = widget.initialAmount!.toStringAsFixed(0);
    }
    _loadCustomer();
  }

  Future<void> _loadCustomer() async {
    final db = context.read<AppDatabase>();
    final c = await db.customerDao.getCustomerById(widget.customerId);
    if (mounted) setState(() => _customer = c);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    _productController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid amount / درست رقم درج کریں')),
      );
      return;
    }

    // Warn if payment exceeds outstanding balance
    if (_type == 'payment' && _customer != null) {
      final outstanding = _customer!.balance;
      if (outstanding <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No outstanding balance / کوئی باقی رقم نہیں'),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
      if (amount > outstanding) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            title: const Text('Overpayment?',
                style: TextStyle(fontWeight: FontWeight.w800)),
            content: Text(
              'Outstanding balance is Rs ${outstanding.toStringAsFixed(0)} '
              'but you entered Rs ${amount.toStringAsFixed(0)}.\n\n'
              'باقی رقم Rs ${outstanding.toStringAsFixed(0)} ہے لیکن آپ نے Rs ${amount.toStringAsFixed(0)} درج کی۔\n\n'
              'Continue anyway?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel / منسوخ'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Continue / جاری رکھیں'),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
      }
    }

    setState(() => _isLoading = true);
    final auth = context.read<AuthController>();
    final txCtrl = context.read<TransactionController>();
    final remCtrl = context.read<ReminderController>();
    final result = await txCtrl.addTransaction(
      customerId: widget.customerId,
      shopId: auth.shopId ?? 1,
      type: _type,
      amount: amount,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      productName: _productController.text.trim().isEmpty
          ? null
          : _productController.text.trim(),
      quantity: double.tryParse(_quantityController.text),
      createdAt: _selectedDate,
    );

    if (!mounted) return;

    if (_type == 'udhaar') {
      final customerName = _customer?.name ?? 'دوست';
      final dateLabel = DateFormat('dd MMM yyyy').format(_selectedDate);
      await remCtrl.addReminder(
        customerId: widget.customerId,
        shopId: auth.shopId ?? 1,
        message:
            'السلام علیکم $customerName، آپ نے Rs ${amount.toStringAsFixed(0)} ادھار لیا تھا ($dateLabel)۔ براہِ کرم جلد ادائیگی کر دیں۔',
        scheduledAt: _selectedDate,
      );
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.pushReplacementNamed(context, AppRouter.receipt, arguments: {
      'transaction': result,
      'customerName': _customer?.name ?? '',
      'customerPhone': _customer?.phone ?? '',
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_customer?.name ?? l10n.addUdhaar),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildTypeToggle(l10n),
              const SizedBox(height: 16),
              // Show current balance so user knows what's outstanding
              if (_customer != null) _buildBalanceBanner(),
              const SizedBox(height: 16),
              Text(
                'Date',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _buildDatePickerRow(),
              const SizedBox(height: 16),
              Text(l10n.amount,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _buildAmountField(l10n),
              const SizedBox(height: 16),
              Text(l10n.product,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _productController,
                decoration: const InputDecoration(
                  hintText: 'Product name (optional)',
                  prefixIcon: Icon(Icons.inventory_2_outlined,
                      color: AppColors.textHint),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.notes,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add a note (optional)',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 40),
                    child: Icon(Icons.notes, color: AppColors.textHint),
                  ),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _type == 'udhaar' ? AppColors.danger : AppColors.success,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(
                        _type == 'udhaar'
                            ? '+ ${l10n.udhaar}'
                            : '- ${l10n.payment}',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceBanner() {
    final balance = _customer!.balance;
    final isPositive = balance > 0;
    final isZero = balance == 0;
    final color = isZero
        ? AppColors.textSecondary
        : isPositive
            ? AppColors.primary
            : AppColors.danger;
    final bg = isZero
        ? AppColors.surfaceLight
        : isPositive
            ? AppColors.primaryLight
            : AppColors.dangerLight;
    final label = isZero
        ? 'Balance cleared / حساب صاف'
        : isPositive
            ? 'Outstanding: Rs ${balance.toStringAsFixed(0)} / باقی رقم'
            : 'Advance paid: Rs ${balance.abs().toStringAsFixed(0)} / پیشگی ادائیگی';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            isZero
                ? Icons.check_circle_outline_rounded
                : isPositive
                    ? Icons.account_balance_wallet_outlined
                    : Icons.info_outline_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerRow() {
    final label =
        '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}';
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 18, color: AppColors.textHint),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textHint),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _selectedDate = picked);
  }

  Widget _buildTypeToggle(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = 'udhaar'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _type == 'udhaar'
                      ? AppColors.danger
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.udhaar,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _type == 'udhaar'
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'ادھار',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _type == 'udhaar'
                            ? Colors.white.withValues(alpha: 0.8)
                            : AppColors.textHint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = 'payment'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _type == 'payment'
                      ? AppColors.success
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.payment,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _type == 'payment'
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'ادائیگی',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _type == 'payment'
                            ? Colors.white.withValues(alpha: 0.8)
                            : AppColors.textHint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountField(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color:
              _type == 'udhaar' ? AppColors.danger : AppColors.success,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Rs',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _type == 'udhaar' ? AppColors.danger : AppColors.success,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(
                hintText: '0',
                hintStyle:
                    TextStyle(color: AppColors.textHint, fontSize: 28),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
