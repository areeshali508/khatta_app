import 'package:drift/drift.dart';
import 'customers_table.dart';

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().references(Customers, #id)();
  IntColumn get shopId => integer()();
  TextColumn get type => text()(); // 'udhaar' or 'payment'
  RealColumn get amount => real()();
  TextColumn get notes => text().nullable()();
  TextColumn get productName => text().nullable()();
  RealColumn get quantity => real().nullable()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
