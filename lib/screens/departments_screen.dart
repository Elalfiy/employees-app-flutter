import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:employees_app/providers/employees_provider.dart';

class DepartmentsScreen extends StatelessWidget {
  const DepartmentsScreen({super.key});

  Future<void> add(BuildContext context) async {
    final con = TextEditingController();
    final pro = context.read<EmployeesProvider>();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New department'),
        content: TextField(controller: con, autofocus: true, decoration: const InputDecoration(labelText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, con.text), child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final error = await pro.addDepartment(name);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Department added')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pro = context.watch<EmployeesProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Departments')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final d in pro.departments)
            Card(
              child: ListTile(
                leading: const Icon(Icons.apartment),
                title: Text(d.name),
                subtitle: Text('${d.employees} ${d.employees == 1 ? 'employee' : 'employees'}'),
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final error = await pro.deleteDepartment(d.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Department deleted')));
                    }
                  },
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(tooltip: 'Add department', onPressed: () => add(context), child: const Icon(Icons.add)),
    );
  }
}
