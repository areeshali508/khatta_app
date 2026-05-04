import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/reminders_table.dart';

part 'reminder_dao.g.dart';

@DriftAccessor(tables: [Reminders])
class ReminderDao extends DatabaseAccessor<AppDatabase>
    with _$ReminderDaoMixin {
  ReminderDao(super.db);

  Future<List<Reminder>> getAllReminders(int shopId) =>
      (select(reminders)..where((r) => r.shopId.equals(shopId))).get();

  Stream<List<Reminder>> watchAllReminders(int shopId) =>
      (select(reminders)..where((r) => r.shopId.equals(shopId))).watch();

  Future<int> insertReminder(RemindersCompanion reminder) =>
      into(reminders).insert(reminder);

  Future<Reminder?> getLatestPendingReminder(
    int shopId,
    int customerId,
  ) {
    return (select(reminders)
          ..where((r) =>
              r.shopId.equals(shopId) &
              r.customerId.equals(customerId) &
              r.isSent.equals(false))
          ..orderBy([(r) => OrderingTerm.desc(r.createdAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<int> updateReminder(int id, RemindersCompanion reminder) {
    return (update(reminders)..where((r) => r.id.equals(id))).write(reminder);
  }

  Future markAsSent(int id) =>
      (update(reminders)..where((r) => r.id.equals(id)))
          .write(const RemindersCompanion(isSent: Value(true)));

  Future<int> deleteReminder(int id) =>
      (delete(reminders)..where((r) => r.id.equals(id))).go();

  Future<int> deleteRemindersByCustomer(int customerId) =>
      (delete(reminders)..where((r) => r.customerId.equals(customerId))).go();
}
