import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/transactions_table.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.db);

  Future<List<Transaction>> getTransactionsByCustomer(int customerId) =>
      (select(transactions)
            ..where((t) => t.customerId.equals(customerId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Stream<List<Transaction>> watchTransactionsByCustomer(int customerId) =>
      (select(transactions)
            ..where((t) => t.customerId.equals(customerId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<List<Transaction>> getTransactionsByShop(int shopId) =>
      (select(transactions)
            ..where((t) => t.shopId.equals(shopId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<Transaction>> getTransactionsByDateRange(
      int shopId, DateTime from, DateTime to) =>
      (select(transactions)
            ..where((t) =>
                t.shopId.equals(shopId) &
                t.createdAt.isBetweenValues(from, to))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<int> insertTransaction(TransactionsCompanion tx) =>
      into(transactions).insert(tx);

  Future<int> deleteTransaction(int id) =>
      (delete(transactions)..where((t) => t.id.equals(id))).go();

  Future<int> deleteTransactionsByCustomer(int customerId) =>
      (delete(transactions)..where((t) => t.customerId.equals(customerId))).go();
}
