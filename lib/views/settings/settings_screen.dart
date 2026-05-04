import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/customer_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shopId = context.read<AuthController>().shopId;
      if (shopId != null) {
        context.read<CustomerController>().loadCustomers(shopId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthController>();
    final settings = context.watch<SettingsController>();
    final custCtrl = context.watch<CustomerController>();
    final currentLanguage = settings.isUrdu ? 'اردو' : 'English';
    final whatsAppStatus = settings.whatsAppRemindersEnabled ? 'Enabled' : 'Disabled';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
          children: [
            _buildHeader(l10n),
            const SizedBox(height: 18),
            _buildProfileCard(auth, custCtrl.totalCustomerCount),
            const SizedBox(height: 16),
            _buildSectionLabel('ACCOUNT', 'اکاؤنٹ'),
            _buildSectionCard(
              children: [
                _buildActionRow(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profile',
                  subtitle: 'پروفائل تبدیل کریں',
                  onTap: () => _editProfile(auth),
                ),
                _buildDivider(),
                _buildActionRow(
                  icon: Icons.shield_outlined,
                  title: 'Privacy & Security',
                  subtitle: 'رازداری اور حفاظت',
                  onTap: () => _showSnack(
                    'Privacy settings coming soon / رازداری کی ترتیبات جلد آئیں گی',
                    backgroundColor: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildSectionLabel('PREFERENCES', 'ترجیحات'),
            _buildSectionCard(
              children: [
                _buildActionRow(
                  icon: Icons.language_rounded,
                  title: l10n.language,
                  subtitle: 'زبان',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currentLanguage,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textHint,
                        size: 20,
                      ),
                    ],
                  ),
                  onTap: () => _showLanguagePicker(settings),
                ),
                _buildDivider(),
                _buildActionRow(
                  icon: Icons.notifications_none_rounded,
                  title: l10n.notifications,
                  subtitle: 'اطلاعات',
                  trailing: Switch.adaptive(
                    value: settings.notificationsEnabled,
                    activeThumbColor: AppColors.primary,
                    activeTrackColor: AppColors.primaryLight,
                    onChanged: settings.setNotificationsEnabled,
                  ),
                  onTap: () => settings
                      .setNotificationsEnabled(!settings.notificationsEnabled),
                ),
                _buildDivider(),
                _buildActionRow(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'WhatsApp Reminders',
                  subtitle: 'واٹس ایپ یاد دہانیاں',
                  trailing: _buildStatusChip(
                    whatsAppStatus,
                    color: settings.whatsAppRemindersEnabled
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    backgroundColor: settings.whatsAppRemindersEnabled
                        ? AppColors.primaryLight
                        : AppColors.surfaceLight,
                  ),
                  onTap: () => settings.setWhatsAppRemindersEnabled(
                    !settings.whatsAppRemindersEnabled,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildSectionLabel('DATA & BACKUP', 'ڈیٹا اور بیک اپ'),
            _buildSectionCard(
              children: [
                _buildActionRow(
                  icon: Icons.backup_outlined,
                  title: 'Backup Data',
                  subtitle: 'ڈیٹا محفوظ کریں',
                  onTap: () => _showSnack(
                    'Backup feature coming soon / بیک اپ فیچر جلد آئے گا',
                    backgroundColor: AppColors.warning,
                  ),
                ),
                _buildDivider(),
                _buildActionRow(
                  icon: Icons.table_chart_outlined,
                  title: 'Export to Excel',
                  subtitle: 'ایکسل میں ایکسپورٹ کریں',
                  onTap: () => _showSnack(
                    'Excel export coming soon / ایکسل ایکسپورٹ جلد آئے گی',
                    backgroundColor: AppColors.warning,
                  ),
                ),
                _buildDivider(),
                _buildActionRow(
                  icon: Icons.delete_outline_rounded,
                  title: 'Clear All Data',
                  subtitle: 'تمام ڈیٹا صاف کریں',
                  iconColor: AppColors.danger,
                  titleColor: AppColors.danger,
                  onTap: _showClearDataInfo,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildSectionLabel('SUPPORT', 'مدد'),
            _buildSectionCard(
              children: [
                _buildActionRow(
                  icon: Icons.info_outline_rounded,
                  title: 'App Version',
                  subtitle: 'ایپ ورژن',
                  trailing: const Text(
                    '1.0.0',
                    style: TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _buildDivider(),
                _buildActionRow(
                  icon: Icons.logout_rounded,
                  title: l10n.logout,
                  subtitle: 'لاگ آؤٹ',
                  iconColor: AppColors.danger,
                  titleColor: AppColors.danger,
                  onTap: () => _confirmLogout(auth, l10n),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settings,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'ترتیبات',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(AuthController auth, int customerCount) {
    final ownerName = auth.ownerName.isNotEmpty ? auth.ownerName : 'Owner';
    final shopName = auth.shopName.isNotEmpty ? auth.shopName : 'Shop not set';
    final phone = auth.phone.isNotEmpty ? auth.phone : 'No phone set';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ownerName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  shopName,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  phone,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                _buildStatusChip(
                  '$customerCount Customers',
                  color: AppColors.primary,
                  backgroundColor: AppColors.primaryLight,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _editProfile(auth),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.edit_outlined,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title, String urdu) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            urdu,
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.divider,
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildActionRow({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color iconColor = AppColors.textSecondary,
    Color titleColor = AppColors.textPrimary,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                (onTap != null
                    ? const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textHint,
                        size: 20,
                      )
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(
    String label, {
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _showLanguagePicker(SettingsController settings) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Choose Language',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'زبان منتخب کریں',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('English'),
                  trailing: settings.locale.languageCode == 'en'
                      ? const Icon(Icons.check_rounded, color: AppColors.primary)
                      : null,
                  onTap: () async {
                    final navigator = Navigator.of(sheetContext);
                    await settings.setLocale('en');
                    if (!mounted) {
                      return;
                    }
                    navigator.pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('اردو'),
                  trailing: settings.locale.languageCode == 'ur'
                      ? const Icon(Icons.check_rounded, color: AppColors.primary)
                      : null,
                  onTap: () async {
                    final navigator = Navigator.of(sheetContext);
                    await settings.setLocale('ur');
                    if (!mounted) {
                      return;
                    }
                    navigator.pop();
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editProfile(AuthController auth) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _EditProfileSheet(auth: auth),
    );
  }

  Future<void> _showClearDataInfo() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear All Data'),
          content: const Text(
            'For safety, this action is not enabled yet. / حفاظت کے لیے یہ فیچر ابھی فعال نہیں ہے۔',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK / ٹھیک ہے'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmLogout(AuthController auth, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logout),
        content: const Text('Are you sure you want to logout? / کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.logout,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final navigator = Navigator.of(context);
    await auth.logout();
    if (!mounted) {
      return;
    }
    navigator.pushNamedAndRemoveUntil(AppRouter.login, (r) => false);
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
}

// ---------------------------------------------------------------------------
// Separate StatefulWidget so controllers are tied to the widget lifecycle,
// preventing "used after dispose" errors caused by MediaQuery rebuilds.
// ---------------------------------------------------------------------------
class _EditProfileSheet extends StatefulWidget {
  final AuthController auth;
  const _EditProfileSheet({required this.auth});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ownerController;
  late final TextEditingController _shopController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _ownerController = TextEditingController(text: widget.auth.ownerName);
    _shopController = TextEditingController(text: widget.auth.shopName);
    _phoneController = TextEditingController(text: widget.auth.phone);
  }

  @override
  void dispose() {
    _ownerController.dispose();
    _shopController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    await widget.auth.saveShopDetails(
      shopId: widget.auth.shopId ?? 1,
      shopName: _shopController.text.trim(),
      ownerName: _ownerController.text.trim(),
    );
    if (_phoneController.text.trim().isNotEmpty) {
      // Update the phone — also updates the shop record in DB
      final phone = _phoneController.text.trim();
      await widget.auth.loginWithPhone(phone);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated / پروفائل اپڈیٹ ہو گیا'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        24,
        16,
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
                    'Edit Profile',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'پروفائل تبدیل کریں',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Owner Name / مالک کا نام',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _ownerController,
                    decoration: const InputDecoration(
                      hintText: 'Ali Ahmad',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Owner name is required / مالک کا نام درج کریں' : null,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Shop Name / دکان کا نام',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _shopController,
                    decoration: const InputDecoration(
                      hintText: 'Ali Store',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Shop name is required / دکان کا نام درج کریں' : null,
                  ),
                  const SizedBox(height: 14),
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
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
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
