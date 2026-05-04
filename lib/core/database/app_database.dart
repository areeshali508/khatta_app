import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'tables/customers_table.dart';
import 'tables/transactions_table.dart';
import 'tables/products_table.dart';
import 'tables/reminders_table.dart';
import 'tables/shop_table.dart';
import 'daos/customer_dao.dart';
import 'daos/transaction_dao.dart';
import 'daos/product_dao.dart';
import 'daos/reminder_dao.dart';
import 'daos/shop_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Shops,
    Customers,
    Transactions,
    Products,
    Reminders,
  ],
  daos: [
    ShopDao,
    CustomerDao,
    TransactionDao,
    ProductDao,
    ReminderDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from == 1) {
            // Reserved for future migrations.
            // Example: await m.addColumn(customers, customers.newColumn);
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'khatta_db',
      web: kIsWeb ? DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js')) : null,
    );
  }
}
