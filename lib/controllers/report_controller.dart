import 'package:flutter/material.dart';
import '../core/database/app_database.dart';

class ReportController extends ChangeNotifier {
  final AppDatabase _db;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String _filter = 'today'; // today, week, month

  ReportController(this._db);

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String get filter => _filter;

  double get totalCredit => _transactions
      .where((t) => t.type == 'udhaar')
      .fold(0, (sum, t) => sum + t.amount);

  double get totalPayment => _transactions
      .where((t) => t.type == 'payment')
      .fold(0, (sum, t) => sum + t.amount);

  double get netBalance => totalCredit - totalPayment;

  Future<void> loadReport(int shopId, String filter) async {
    _filter = filter;
    _isLoading = true;
    notifyListeners();

    final now = DateTime.now();
    DateTime from;
    switch (filter) {
      case 'week':
        from = now.subtract(const Duration(days: 7));
        break;
      case 'month':
        from = DateTime(now.year, now.month, 1);
        break;
      default:
        from = DateTime(now.year, now.month, now.day);
    }

    try {
      _transactions = await _db.transactionDao
          .getTransactionsByDateRange(shopId, from, now);
    } catch (_) {
      _transactions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, double> getDailyTotals() {
    final Map<String, double> dailyMap = {};
    for (final tx in _transactions) {
      final date = tx.createdAt;
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      dailyMap[key] = (dailyMap[key] ?? 0) +
          (tx.type == 'udhaar' ? tx.amount : -tx.amount);
    }
    return dailyMap;
  }
}
