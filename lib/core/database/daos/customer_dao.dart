import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/customers_table.dart';

part 'customer_dao.g.dart';

@DriftAccessor(tables: [Customers])
class CustomerDao extends DatabaseAccessor<AppDatabase>
    with _$CustomerDaoMixin {
  CustomerDao(super.db);

  Future<List<Customer>> getAllCustomers(int shopId) =>
      (select(customers)
            ..where((c) => c.shopId.equals(shopId))
            ..orderBy([(c) => OrderingTerm.desc(c.updatedAt)]))
          .get();

  Stream<List<Customer>> watchAllCustomers(int shopId) =>
      (select(customers)
            ..where((c) => c.shopId.equals(shopId))
            ..orderBy([(c) => OrderingTerm.desc(c.updatedAt)]))
          .watch();

  Future<Customer?> getCustomerById(int id) =>
      (select(customers)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<int> insertCustomer(CustomersCompanion customer) =>
      into(customers).insert(customer);

  Future<bool> updateCustomer(CustomersCompanion customer) =>
      update(customers).replace(customer);

  Future<int> deleteCustomer(int id) =>
      (delete(customers)..where((c) => c.id.equals(id))).go();

  Future<List<Customer>> searchCustomers(int shopId, String query) =>
      (select(customers)
            ..where((c) =>
                c.shopId.equals(shopId) &
                (c.name.like('%$query%') | c.phone.like('%$query%')))
            ..orderBy([(c) => OrderingTerm.desc(c.updatedAt)]))
          .get();

  Future updateBalance(int customerId, double newBalance) =>
      (update(customers)..where((c) => c.id.equals(customerId)))
          .write(
        CustomersCompanion(
          balance: Value(newBalance),
          updatedAt: Value(DateTime.now()),
        ),
      );
}
