import 'package:drift/drift.dart';

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  RealColumn get price => real().withDefault(const Constant(0.0))();
  TextColumn get unit => text().nullable()();
  TextColumn get barcode => text().nullable()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
