import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../core/database/app_database.dart';

class TransactionController extends ChangeNotifier {
  final AppDatabase _db;
  List<Transaction> _transactions = [];
  bool _isLoading = false;

  TransactionController(this._db);

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  Future<void> loadTransactions(int customerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _transactions =
          await _db.transactionDao.getTransactionsByCustomer(customerId);
    } catch (_) {
      _transactions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> addTransaction({
    required int customerId,
    required int shopId,
    required String type,
    required double amount,
    String? notes,
    String? productName,
    double? quantity,
    DateTime? createdAt,
  }) async {
    final effectiveCreatedAt = createdAt ?? DateTime.now();

    // Wrap insert + balance update in a single DB transaction so they
    // are always consistent — no partial state if the app crashes mid-way.
    late int txId;
    late double? newBalance;

    await _db.transaction(() async {
      txId = await _db.transactionDao.insertTransaction(
        TransactionsCompanion(
          customerId: drift.Value(customerId),
          shopId: drift.Value(shopId),
          type: drift.Value(type),
          amount: drift.Value(amount),
          notes: drift.Value(notes),
          productName: drift.Value(productName),
          quantity: drift.Value(quantity),
          createdAt: drift.Value(effectiveCreatedAt),
          isSynced: const drift.Value(false),
        ),
      );

      final customer = await _db.customerDao.getCustomerById(customerId);
      if (customer != null) {
        newBalance = customer.balance +
            (type == 'udhaar' ? amount : -amount);
        await _db.customerDao.updateBalance(customerId, newBalance!);
      }
    });

    await loadTransactions(customerId);
    return {
      'id': txId,
      'customerId': customerId,
      'type': type,
      'amount': amount,
      'notes': notes,
      'productName': productName,
      'quantity': quantity,
      'newBalance': newBalance,
      'createdAt': effectiveCreatedAt,
    };
  }

  Future<void> deleteTransaction(int id, int customerId, int shopId,
      String type, double amount) async {
    // Wrap delete + balance reversal in a single DB transaction.
    await _db.transaction(() async {
      await _db.transactionDao.deleteTransaction(id);
      final customer = await _db.customerDao.getCustomerById(customerId);
      if (customer != null) {
        // Reverse the effect: udhaar added to balance, so subtract; payment subtracted, so add back.
        final newBalance = customer.balance +
            (type == 'udhaar' ? -amount : amount);
        await _db.customerDao.updateBalance(customerId, newBalance);
      }
    });
    await loadTransactions(customerId);
  }

  Stream<List<Transaction>> watchTransactions(int customerId) =>
      _db.transactionDao.watchTransactionsByCustomer(customerId);
}
