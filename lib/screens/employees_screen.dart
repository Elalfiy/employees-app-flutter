import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:employees_app/models/employee.dart';
import 'package:employees_app/providers/employees_provider.dart';
import 'package:employees_app/screens/departments_screen.dart';
import 'package:employees_app/screens/employee_form_screen.dart';
import 'package:employees_app/screens/login_screen.dart';
import 'package:employees_app/screens/stats_screen.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  @override
  void initState() {
    super.initState();
    final pro = context.read<EmployeesProvider>();
    Future.microtask(() => pro.loadAll());
  }

  Future<void> delete(Employee e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete employee'),
        content: Text('Delete ${e.fullName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final error = await context.read<EmployeesProvider>().delete(e.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Employee deleted')));
  }

  void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final pro = context.watch<EmployeesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        actions: [
          IconButton(tooltip: 'Statistics', icon: const Icon(Icons.bar_chart), onPressed: () => open(const StatsScreen())),
          IconButton(tooltip: 'Departments', icon: const Icon(Icons.apartment), onPressed: () => open(const DepartmentsScreen())),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              pro.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    decoration: const InputDecoration(hintText: 'Search by name or job', prefixIcon: Icon(Icons.search), isDense: true),
                    onSubmitted: pro.setSearch,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<int?>(
                    initialValue: pro.departmentId,
                    isDense: true,
                    decoration: const InputDecoration(isDense: true),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All departments')),
                      for (final d in pro.departments) DropdownMenuItem(value: d.id, child: Text(d.name)),
                    ],
                    onChanged: pro.setDepartment,
                  ),
                ),
              ],
            ),
          ),
          if (pro.loading) const LinearProgressIndicator(),
          if (pro.error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(pro.error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: pro.employees.isEmpty && !pro.loading
                ? const Center(child: Text('No employees found'))
                : ListView.builder(
                    itemCount: pro.employees.length,
                    itemBuilder: (_, i) {
                      final e = pro.employees[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: e.isActive ? Theme.of(context).colorScheme.primaryContainer : Colors.grey.shade300,
                            child: Text(e.fullName[0]),
                          ),
                          title: Text(e.fullName),
                          subtitle: Text('${e.jobTitle} · ${e.departmentName}${e.isActive ? '' : ' · not active'}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${e.salary.toStringAsFixed(0)} EGP'),
                              IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: () => delete(e)),
                            ],
                          ),
                          onTap: () => open(EmployeeFormScreen(employee: e)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(tooltip: 'Previous page', onPressed: pro.page > 1 ? () => pro.goTo(pro.page - 1) : null, icon: const Icon(Icons.chevron_left)),
              Text('Page ${pro.page} of ${pro.pages}  (${pro.total} ${pro.total == 1 ? 'employee' : 'employees'})'),
              IconButton(tooltip: 'Next page', onPressed: pro.page < pro.pages ? () => pro.goTo(pro.page + 1) : null, icon: const Icon(Icons.chevron_right)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => open(const EmployeeFormScreen()),
        icon: const Icon(Icons.person_add),
        label: const Text('Add employee'),
      ),
    );
  }
}
