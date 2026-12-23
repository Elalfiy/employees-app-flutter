import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:employees_app/models/employee.dart';
import 'package:employees_app/providers/employees_provider.dart';

class EmployeeFormScreen extends StatefulWidget {
  final Employee? employee;
  const EmployeeFormScreen({super.key, this.employee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final formKey = GlobalKey<FormState>();
  late final nameCon = TextEditingController(text: widget.employee?.fullName);
  late final emailCon = TextEditingController(text: widget.employee?.email);
  late final phoneCon = TextEditingController(text: widget.employee?.phone);
  late final jobCon = TextEditingController(text: widget.employee?.jobTitle);
  late final salaryCon = TextEditingController(text: widget.employee?.salary.toStringAsFixed(0));
  late DateTime hireDate = widget.employee?.hireDate ?? DateTime.now();
  late bool active = widget.employee?.isActive ?? true;
  late int? departmentId = widget.employee?.departmentId;
  bool saving = false;

  Future<void> pickDate() async {
    final d = await showDatePicker(context: context, initialDate: hireDate, firstDate: DateTime(2000), lastDate: DateTime.now());
    if (d != null) setState(() => hireDate = d);
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    final e = Employee(
      id: widget.employee?.id ?? 0,
      fullName: nameCon.text.trim(),
      email: emailCon.text.trim(),
      phone: phoneCon.text.trim(),
      jobTitle: jobCon.text.trim(),
      salary: double.parse(salaryCon.text),
      hireDate: hireDate,
      isActive: active,
      departmentId: departmentId!,
    );
    final error = await context.read<EmployeesProvider>().save(e, id: widget.employee?.id);
    if (!mounted) return;
    setState(() => saving = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    Navigator.pop(context);
  }

  String? required(String? v) => v == null || v.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final departments = context.watch<EmployeesProvider>().departments;

    return Scaffold(
      appBar: AppBar(title: Text(widget.employee == null ? 'Add employee' : 'Edit employee')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(controller: nameCon, decoration: const InputDecoration(labelText: 'Full name'), validator: required),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCon,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneCon,
                    decoration: const InputDecoration(labelText: 'Phone'),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.trim().length < 10 ? 'Enter a valid phone' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(controller: jobCon, decoration: const InputDecoration(labelText: 'Job title'), validator: required),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: salaryCon,
                    decoration: const InputDecoration(labelText: 'Salary (EGP)'),
                    keyboardType: TextInputType.number,
                    validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Salary must be more than 0' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: departmentId,
                    decoration: const InputDecoration(labelText: 'Department'),
                    items: [for (final d in departments) DropdownMenuItem(value: d.id, child: Text(d.name))],
                    onChanged: (v) => setState(() => departmentId = v),
                    validator: (v) => v == null ? 'Choose a department' : null,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event),
                    title: const Text('Hire date'),
                    subtitle: Text(date(hireDate)),
                    trailing: TextButton(onPressed: pickDate, child: const Text('Change')),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: active,
                    onChanged: (v) => setState(() => active = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(onPressed: saving ? null : save, child: const Text('Save')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
