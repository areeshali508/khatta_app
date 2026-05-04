import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/customer_controller.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_localizations.dart';

class AddCustomerScreen extends StatefulWidget {
  final double? quickAmount;
  final String? quickType;
  final int? shopId;

  const AddCustomerScreen({
    super.key,
    this.quickAmount,
    this.quickType,
    this.shopId,
  });

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final auth = context.read<AuthController>();
    final shopId = widget.shopId ?? auth.shopId;
    if (shopId == null) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No shop found. Please set up your shop first. / پہلے دکان بنائیں'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final customerId = await context.read<CustomerController>().addCustomer(
          shopId: shopId,
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          address: _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (widget.quickAmount != null && widget.quickType != null) {
      Navigator.pushReplacementNamed(
        context,
        AppRouter.addTransaction,
        arguments: {
          'customerId': customerId,
          'type': widget.quickType,
          'amount': widget.quickAmount,
        },
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(l10n.addCustomer)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                if (widget.quickAmount != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.quickType == 'udhaar'
                          ? AppColors.dangerLight
                          : AppColors.successLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.quickType == 'udhaar'
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: widget.quickType == 'udhaar'
                              ? AppColors.danger
                              : AppColors.success,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Rs ${widget.quickAmount!.toStringAsFixed(0)} ${widget.quickType == 'udhaar' ? 'Udhaar' : 'Payment'}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: widget.quickType == 'udhaar'
                                ? AppColors.danger
                                : AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                Text(l10n.name,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Ali Ahmad',
                    prefixIcon: Icon(Icons.person_outline,
                        color: AppColors.textHint),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                Text(l10n.phone,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    hintText: '03xxxxxxxxx (optional)',
                    prefixIcon: Icon(Icons.phone_outlined,
                        color: AppColors.textHint),
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.address,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    hintText: 'Address (optional)',
                    prefixIcon: Icon(Icons.location_on_outlined,
                        color: AppColors.textHint),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(l10n.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
