import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, double> _categoryTotals = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final transactions = await DatabaseHelper.instance.getAll();
    final expenses = transactions.where((t) => t.isExpense);

    final Map<String, double> totals = {};
    for (var t in expenses) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }

    setState(() => _categoryTotals = totals);
  }

  @override
  Widget build(BuildContext context) {
    if (_categoryTotals.isEmpty) {
      return const Center(child: Text('Нет данных для статистики'));
    }

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];
    final sections =
        _categoryTotals.entries.toList().asMap().entries.map((entry) {
          final index = entry.key;
          final cat = entry.value.key;
          final amount = entry.value.value;
          final total = _categoryTotals.values.reduce((a, b) => a + b);
          final percent = amount / total;

          return PieChartSectionData(
            color: colors[index % colors.length],
            value: amount,
            title: '${(percent * 100).toStringAsFixed(1)}%\n$cat',
            radius: 100,
            titleStyle: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          );
        }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Статистика расходов')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: PieChart(PieChartData(sections: sections)),
      ),
    );
  }
}
