import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/reminder_controller.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routes/app_router.dart';
import '../../core/theme/app_colors.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  String _selectedFilter = 'all';
  bool _retryScheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReminders();
    });
  }

  Future<void> _loadReminders() async {
    _retryScheduled = false;
    final shopId = context.read<AuthController>().shopId;
    if (shopId == null) return;
    await context.read<ReminderController>().loadReminders(shopId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remCtrl = context.watch<ReminderController>();
    final joinedItems = remCtrl.reminderItems;
    // One-time retry if reminders loaded but join hasn't resolved yet.
    // Guard with _retryScheduled to prevent repeated rebuild loops.
    if (!remCtrl.isLoading && remCtrl.reminders.isNotEmpty && joinedItems.isEmpty && !_retryScheduled) {
      _retryScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadReminders();
      });
    }

    // Only show reminders where the customer still owes money (balance > 0).
    // Zero or negative balance means they've fully paid — no reminder needed.
    final pendingItems = joinedItems
        .where((item) => !item.reminder.isSent && _customerBalance(item) > 0)
        .toList()
      ..sort((a, b) => _customerBalance(b).compareTo(_customerBalance(a)));
    final highCount =
        pendingItems.where((item) => _priorityFor(item) == 'high').length;
    final mediumCount =
        pendingItems.where((item) => _priorityFor(item) == 'medium').length;
    final filteredItems = pendingItems.where(_matchesFilter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: remCtrl.isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadReminders,
                child: ListView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 120),
                  children: [
                    _buildTopBar(l10n, pendingItems, remCtrl),
                    const SizedBox(height: 16),
                    _buildSummaryCard(remCtrl),
                    const SizedBox(height: 14),
                    _buildFilterBar(
                      allCount: pendingItems.length,
                      highCount: highCount,
                      mediumCount: mediumCount,
                    ),
                    const SizedBox(height: 14),
                    _buildTipCard(),
                    const SizedBox(height: 14),
                    if (pendingItems.isEmpty)
                      _buildEmpty(l10n)
                    else if (filteredItems.isEmpty)
                      _buildFilterEmptyState()
                    else
                      ...filteredItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildReminderCard(item, remCtrl),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTopBar(
    AppLocalizations l10n,
    List<ReminderWithCustomer> pendingItems,
    ReminderController remCtrl,
  ) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.reminders,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text(
                    'یاد دہانیاں',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Opacity(
          opacity: pendingItems.isEmpty ? 0.55 : 1,
          child: IgnorePointer(
            ignoring: pendingItems.isEmpty,
            child: GestureDetector(
              onTap: () => _sendAll(pendingItems, remCtrl),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8A00), Color(0xFFFF6500)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF7A00).withValues(alpha: 0.22),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.send_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Send All',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(ReminderController remCtrl) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF8A00), Color(0xFFFF5B00)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF7A00).withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pending Reminders',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${remCtrl.pendingCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Total Rs ${remCtrl.pendingCollectAmount.toStringAsFixed(0)} to collect',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 96,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sent Today',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${remCtrl.sentTodayCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar({
    required int allCount,
    required int highCount,
    required int mediumCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(child: _buildFilterButton('All', allCount, 'all')),
          Expanded(child: _buildFilterButton('High', highCount, 'high')),
          Expanded(child: _buildFilterButton('Medium', mediumCount, 'medium')),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, int count, String value) {
    final isSelected = _selectedFilter == value;

    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          '$label ($count)',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD9E8FF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: Color(0xFF4C7CF0),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pro Tip',
                  style: TextStyle(
                    color: Color(0xFF4C7CF0),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'WhatsApp reminders get 3x more responses than SMS',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.notifications_active_outlined,
            size: 58,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.reminders,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'No pending reminders right now / ابھی کوئی زیر التوا یاد دہانی نہیں',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'No reminders in this filter / اس فلٹر میں کوئی یاد دہانی نہیں',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildReminderCard(ReminderWithCustomer item, ReminderController remCtrl) {
    final customer = item.customer;
    final name = customer?.name ?? 'Customer';
    final phone = customer?.phone?.trim() ?? '';
    final amount = _customerBalance(item);
    final priority = _priorityFor(item);
    final isHigh = priority == 'high';
    final priorityColor = isHigh ? AppColors.danger : AppColors.warning;
    final priorityBackground = isHigh ? AppColors.dangerLight : AppColors.warningLight;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Dismissible(
      key: Key(item.reminder.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => remCtrl.deleteReminder(item.reminder.id, item.reminder.shopId),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isHigh ? const Color(0xFFFFE3E3) : const Color(0xFFFFECE1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: priorityColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: priorityBackground,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isHigh ? 'High' : 'Medium',
                              style: TextStyle(
                                color: priorityColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        phone.isNotEmpty ? phone : 'No phone number',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            color: AppColors.textHint,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _relativeDate(
                              item.reminder.scheduledAt ?? item.reminder.createdAt,
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rs ${amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFF5B00),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _openCustomer(item.reminder.customerId),
                      child: const Text(
                        'Details ›',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if ((item.reminder.message?.trim().isNotEmpty ?? false)) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item.reminder.message!.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    label: 'WhatsApp',
                    color: const Color(0xFF12C95A),
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: () => _sendViaWhatsApp(item, remCtrl),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionButton(
                    label: 'SMS',
                    color: const Color(0xFF347CF7),
                    icon: Icons.sms_outlined,
                    onTap: () => _sendViaSms(item, remCtrl),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _priorityFor(ReminderWithCustomer item) {
    return _customerBalance(item) >= 3000 ? 'high' : 'medium';
  }

  bool _matchesFilter(ReminderWithCustomer item) {
    if (_selectedFilter == 'all') {
      return true;
    }
    return _priorityFor(item) == _selectedFilter;
  }

  double _customerBalance(ReminderWithCustomer item) {
    return (item.customer?.balance ?? 0).abs();
  }

  String _relativeDate(DateTime date) {
    final now = DateTime.now();
    if (_isSameDay(now, date)) {
      return 'Today';
    }
    final difference = now.difference(date).inDays;
    if (difference <= 1) {
      return '1 day ago';
    }
    if (difference <= 6) {
      return '$difference days ago';
    }
    return DateFormat('dd MMM').format(date);
  }

  Future<void> _sendAll(
    List<ReminderWithCustomer> pendingItems,
    ReminderController remCtrl,
  ) async {
    if (pendingItems.isEmpty) {
      _showSnack(
        'No pending reminders / کوئی زیر التوا یاد دہانی نہیں',
        backgroundColor: AppColors.warning,
      );
      return;
    }

    // Only send to customers who still owe money
    final withBalance = pendingItems
        .where((item) => _customerBalance(item) > 0)
        .toList();
    final clearedCount = pendingItems.length - withBalance.length;

    final sendable = withBalance
        .where((item) =>
            _normalizePhoneForWhatsApp(item.customer?.phone?.trim() ?? '')
                .isNotEmpty)
        .toList();
    final noPhoneCount = withBalance.length - sendable.length;

    // Confirm before sending
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Send All Reminders',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('یاد دہانیاں بھیجیں',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 12),
            _dialogRow(Icons.send_rounded, AppColors.success,
                '${sendable.length} will be sent via WhatsApp'),
            if (noPhoneCount > 0) ...[
              const SizedBox(height: 8),
              _dialogRow(Icons.phone_disabled_outlined, AppColors.warning,
                  '$noPhoneCount skipped (no phone number)'),
            ],
            if (clearedCount > 0) ...[
              const SizedBox(height: 8),
              _dialogRow(Icons.check_circle_outline_rounded, AppColors.success,
                  '$clearedCount skipped (balance cleared ✓)'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel / منسوخ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF12C95A),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Send / بھیجیں',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    if (sendable.isEmpty) {
      _showSnack(
        'No reminders to send / بھیجنے کے لیے کوئی یاد دہانی نہیں',
        backgroundColor: AppColors.warning,
      );
      return;
    }

    int sentCount = 0;
    final shopId = pendingItems.first.reminder.shopId;

    for (final item in sendable) {
      if (!mounted) break;
      final normalizedPhone =
          _normalizePhoneForWhatsApp(item.customer?.phone?.trim() ?? '');
      final uri = Uri.https(
        'wa.me',
        '/$normalizedPhone',
        {'text': _reminderMessage(item)},
      );
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        await remCtrl.markAsSent(item.reminder.id, shopId);
        sentCount++;
        await Future.delayed(const Duration(milliseconds: 600));
      } catch (_) {
        // skip this item if launch fails
      }    }

    if (!mounted) return;

    final skippedMsg = noPhoneCount > 0 ? ', $noPhoneCount skipped' : '';
    _showSnack(
      '$sentCount sent$skippedMsg / $sentCount بھیجی گئیں',
      backgroundColor: sentCount > 0 ? AppColors.success : AppColors.warning,
    );
  }

  Widget _dialogRow(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textPrimary)),
        ),
      ],
    );
  }

  Future<void> _sendViaWhatsApp(
    ReminderWithCustomer item,
    ReminderController remCtrl,
  ) async {
    if (_customerBalance(item) <= 0) {
      _showSnack(
        'Balance cleared — no reminder needed / رقم ادا ہو چکی ہے',
        backgroundColor: AppColors.success,
      );
      return;
    }

    final phone = item.customer?.phone?.trim() ?? '';
    final normalizedPhone = _normalizePhoneForWhatsApp(phone);
    if (normalizedPhone.isEmpty) {
      _showSnack(
        'Phone number not available / فون نمبر موجود نہیں',
        backgroundColor: AppColors.danger,
      );
      return;
    }

    final uri = Uri.https(
      'wa.me',
      '/$normalizedPhone',
      {'text': _reminderMessage(item)},
    );

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      await remCtrl.markAsSent(item.reminder.id, item.reminder.shopId);
      _showSnack(
        'WhatsApp reminder sent / واٹس ایپ یاد دہانی بھیج دی گئی',
        backgroundColor: AppColors.success,
      );
    } catch (_) {
      _showSnack(
        'Unable to open WhatsApp / واٹس ایپ نہیں کھل سکا',
        backgroundColor: AppColors.danger,
      );
    }
  }

  Future<void> _sendViaSms(
    ReminderWithCustomer item,
    ReminderController remCtrl,
  ) async {
    if (_customerBalance(item) <= 0) {
      _showSnack(
        'Balance cleared — no reminder needed / رقم ادا ہو چکی ہے',
        backgroundColor: AppColors.success,
      );
      return;
    }

    final phone = item.customer?.phone?.trim() ?? '';
    if (phone.isEmpty) {
      _showSnack(
        'Phone number not available / فون نمبر موجود نہیں',
        backgroundColor: AppColors.danger,
      );
      return;
    }

    final uri = Uri(
      scheme: 'sms',
      path: phone,
      queryParameters: {'body': _reminderMessage(item)},
    );

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      await remCtrl.markAsSent(item.reminder.id, item.reminder.shopId);
      _showSnack(
        'SMS reminder sent / ایس ایم ایس یاد دہانی بھیج دی گئی',
        backgroundColor: AppColors.success,
      );
    } catch (_) {
      _showSnack(
        'Unable to open SMS / ایس ایم ایس نہیں کھل سکا',
        backgroundColor: AppColors.danger,
      );
    }
  }

  String _reminderMessage(ReminderWithCustomer item) {
    final customerName = item.customer?.name ?? 'دوست';
    final remainingBalance = _customerBalance(item);

    // Extract original udhaar amount from the stored message if available.
    // The message format set at transaction time is:
    // "السلام علیکم <name>، آپ نے Rs <amount> ادھار لیا تھا (<date>)۔ ..."
    double? originalAmount;
    final stored = item.reminder.message?.trim() ?? '';
    final amountMatch = RegExp(r'Rs\s*(\d+(?:\.\d+)?)').firstMatch(stored);
    if (amountMatch != null) {
      originalAmount = double.tryParse(amountMatch.group(1) ?? '');
    }

    final remainingStr = remainingBalance.toStringAsFixed(0);

    if (originalAmount != null && originalAmount > remainingBalance) {
      final originalStr = originalAmount.toStringAsFixed(0);
      final paidStr = (originalAmount - remainingBalance).toStringAsFixed(0);
      return 'السلام علیکم $customerName،\n\n'
          '📋 کل ادھار: Rs $originalStr\n'
          '✅ ادا شدہ: Rs $paidStr\n'
          '⏳ باقی رقم: Rs $remainingStr\n\n'
          'براہِ کرم باقی رقم جلد ادا کر دیں۔ شکریہ 🙏';
    }

    return 'السلام علیکم $customerName،\n\n'
        '⏳ باقی رقم: Rs $remainingStr\n\n'
        'براہِ کرم جلد ادائیگی کر دیں۔ شکریہ 🙏';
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

  void _openCustomer(int customerId) {
    Navigator.pushNamed(
      context,
      AppRouter.customerDetail,
      arguments: {'customerId': customerId},
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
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
