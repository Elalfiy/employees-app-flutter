import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:employees_app/providers/employees_provider.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    final pro = context.read<EmployeesProvider>();
    Future.microtask(() => pro.loadStats());
  }

  Widget box(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<EmployeesProvider>().stats;
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Row(children: [
                  box('Employees', '${s['total']}', Icons.people),
                  box('Active', '${s['active']}', Icons.check_circle),
                  box('Avg salary', (s['averageSalary'] as num).toStringAsFixed(0), Icons.payments),
                ]),
                const SizedBox(height: 12),
                const Text('  By department', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                for (final d in s['departments'] as List)
                  Card(
                    child: ListTile(
                      title: Text(d['department']),
                      subtitle: Text('Salaries: ${(d['totalSalary'] as num).toStringAsFixed(0)} EGP'),
                      trailing: Text('${d['count']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
    );
  }
}
