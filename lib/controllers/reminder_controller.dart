import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../core/database/app_database.dart';

class ReminderWithCustomer {
  final Reminder reminder;
  final Customer? customer;

  const ReminderWithCustomer({
    required this.reminder,
    required this.customer,
  });
}

class ReminderController extends ChangeNotifier {
  final AppDatabase _db;
  List<Reminder> _reminders = [];
  List<ReminderWithCustomer> _reminderItems = [];
  bool _isLoading = false;

  ReminderController(this._db);

  List<Reminder> get reminders => _reminders;

  List<ReminderWithCustomer> get reminderItems => _reminderItems;

  bool get isLoading => _isLoading;
  int get pendingCount =>
      reminderItems.where((item) => !item.reminder.isSent).length;
  int get sentTodayCount => reminderItems
      .where((item) =>
          item.reminder.isSent && _isSameDay(item.reminder.createdAt, DateTime.now()))
      .length;
  double get pendingCollectAmount => reminderItems
      .where((item) => !item.reminder.isSent)
      .fold(0.0, (sum, item) {
        final balance = item.customer?.balance ?? 0;
        return sum + (balance > 0 ? balance : 0);
      });

  Future<void> loadReminders(int shopId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _reminders = await _db.reminderDao.getAllReminders(shopId);
      // Use Future.wait with error handling per item so one bad lookup
      // doesn't abort the entire list.
      _reminderItems = await Future.wait(
        _reminders.map((reminder) async {
          try {
            final customer =
                await _db.customerDao.getCustomerById(reminder.customerId);
            return ReminderWithCustomer(reminder: reminder, customer: customer);
          } catch (_) {
            return ReminderWithCustomer(reminder: reminder, customer: null);
          }
        }),
      );
    } catch (_) {
      _reminders = [];
      _reminderItems = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addReminder({
    required int customerId,
    required int shopId,
    String? message,
    DateTime? scheduledAt,
  }) async {
    final existing =
        await _db.reminderDao.getLatestPendingReminder(shopId, customerId);
    if (existing != null) {
      await _db.reminderDao.updateReminder(
        existing.id,
        RemindersCompanion(
          message: drift.Value(message),
          scheduledAt: drift.Value(scheduledAt),
        ),
      );
    } else {
      await _db.reminderDao.insertReminder(
        RemindersCompanion(
          customerId: drift.Value(customerId),
          shopId: drift.Value(shopId),
          message: drift.Value(message),
          isSent: const drift.Value(false),
          scheduledAt: drift.Value(scheduledAt),
        ),
      );
    }
    await loadReminders(shopId);
  }

  Future<void> markAsSent(int id, int shopId) async {
    await _db.reminderDao.markAsSent(id);
    await loadReminders(shopId);
  }

  Future<void> markAllAsSent(Iterable<int> ids, int shopId) async {
    for (final id in ids) {
      await _db.reminderDao.markAsSent(id);
    }
    await loadReminders(shopId);
  }

  Future<void> deleteReminder(int id, int shopId) async {
    await _db.reminderDao.deleteReminder(id);
    await loadReminders(shopId);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
