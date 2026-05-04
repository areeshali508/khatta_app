import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/report_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shopId = context.read<AuthController>().shopId;
      if (shopId != null) {
        context.read<ReportController>().loadReport(shopId, 'today');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rCtrl = context.watch<ReportController>();
    final auth = context.read<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.reports)),
      body: Column(
        children: [
          _buildFilterBar(rCtrl, auth, l10n),
          Expanded(
            child: rCtrl.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildContent(rCtrl, l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(
      ReportController rCtrl, AuthController auth, AppLocalizations l10n) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _filterBtn(l10n.today, 'today', rCtrl, auth),
          const SizedBox(width: 8),
          _filterBtn(l10n.week, 'week', rCtrl, auth),
          const SizedBox(width: 8),
          _filterBtn(l10n.month, 'month', rCtrl, auth),
        ],
      ),
    );
  }

  Widget _filterBtn(String label, String value, ReportController rCtrl,
      AuthController auth) {
    final isSelected = rCtrl.filter == value;
    return GestureDetector(
      onTap: () {
        final shopId = auth.shopId;
        if (shopId != null) rCtrl.loadReport(shopId, value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ReportController rCtrl, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _statCard(
                  label: l10n.totalCredit,
                  urdu: 'کل ادھار',
                  amount: rCtrl.totalCredit,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  label: l10n.totalPayment,
                  urdu: 'کل ادائیگی',
                  amount: rCtrl.totalPayment,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _statCard(
            label: l10n.netBalance,
            urdu: 'خالص بیلنس',
            amount: rCtrl.netBalance,
            color: AppColors.primary,
            fullWidth: true,
          ),
          const SizedBox(height: 20),
          if (rCtrl.transactions.isNotEmpty) _buildChart(rCtrl),
          const SizedBox(height: 20),
          _buildTransactionList(rCtrl, l10n),
        ],
      ),
    );
  }

  Widget _statCard({
    required String label,
    required String urdu,
    required double amount,
    required Color color,
    bool fullWidth = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
          Text(urdu,
              style: const TextStyle(
                  color: AppColors.textHint, fontSize: 10)),
          const SizedBox(height: 6),
          Text(
            'Rs ${amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(ReportController rCtrl) {
    final dailyTotals = rCtrl.getDailyTotals();
    final entries = dailyTotals.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barGroups: entries.asMap().entries.map((e) {
            final val = e.value.value;
            return BarChartGroupData(x: e.key, barRods: [
              BarChartRodData(
                toY: val.abs(),
                color: val >= 0 ? AppColors.success : AppColors.danger,
                width: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            ]);
          }).toList(),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, meta) {
                  final idx = v.toInt();
                  if (idx < entries.length) {
                    return Text(entries[idx].key,
                        style: const TextStyle(fontSize: 9));
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildTransactionList(ReportController rCtrl, AppLocalizations l10n) {
    if (rCtrl.transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(l10n.noTransactions,
              style: const TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Transactions',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        ...rCtrl.transactions.map((tx) {
          final isUdhaar = tx.type == 'udhaar';
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  isUdhaar ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isUdhaar ? AppColors.danger : AppColors.success,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    DateFormat('dd MMM, hh:mm a').format(tx.createdAt),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                ),
                Text(
                  'Rs ${tx.amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: isUdhaar ? AppColors.danger : AppColors.success,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
