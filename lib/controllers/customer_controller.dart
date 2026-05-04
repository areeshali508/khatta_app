import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../core/database/app_database.dart';

class CustomerController extends ChangeNotifier {
  final AppDatabase _db;
  List<Customer> _customers = [];
  List<Customer> _filtered = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _filter = 'all'; // all, owe_me, i_owe

  CustomerController(this._db);

  List<Customer> get customers => _filtered;
  bool get isLoading => _isLoading;
  String get filter => _filter;
  int get totalCustomerCount => _customers.length;
  int get oweMeCount => _customers.where((c) => c.balance > 0).length;
  int get iOweCount => _customers.where((c) => c.balance < 0).length;

  Future<void> loadCustomers(int shopId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _customers = await _db.customerDao.getAllCustomers(shopId);
      _applyFilter();
    } catch (_) {
      _customers = [];
      _filtered = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String f) {
    _filter = f;
    _applyFilter();
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    var list = _customers;
    if (_searchQuery.isNotEmpty) {
      list = list
          .where((c) =>
              c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              (c.phone ?? '').contains(_searchQuery))
          .toList();
    }
    switch (_filter) {
      case 'owe_me':
        list = list.where((c) => c.balance > 0).toList();
        break;
      case 'i_owe':
        list = list.where((c) => c.balance < 0).toList();
        break;
    }
    _filtered = list;
  }

  Future<int> addCustomer({
    required int shopId,
    required String name,
    String? phone,
    String? address,
  }) async {
    final id = await _db.customerDao.insertCustomer(
      CustomersCompanion(
        shopId: drift.Value(shopId),
        name: drift.Value(name),
        phone: drift.Value(phone),
        address: drift.Value(address),
        balance: const drift.Value(0.0),
      ),
    );
    await loadCustomers(shopId);
    return id;
  }

  Future<Customer?> getCustomer(int id) =>
      _db.customerDao.getCustomerById(id);

  double get totalYouGet => _customers
      .where((c) => c.balance > 0)
      .fold(0, (sum, c) => sum + c.balance);

  double get totalYouPay => _customers
      .where((c) => c.balance < 0)
      .fold(0, (sum, c) => sum + c.balance.abs());

  Future<void> deleteCustomer(int id, int shopId) async {
    // Delete related reminders and transactions first to avoid orphaned records,
    // then delete the customer — all in one atomic DB transaction.
    await _db.transaction(() async {
      await _db.reminderDao.deleteRemindersByCustomer(id);
      await _db.transactionDao.deleteTransactionsByCustomer(id);
      await _db.customerDao.deleteCustomer(id);
    });
    await loadCustomers(shopId);
  }
}
