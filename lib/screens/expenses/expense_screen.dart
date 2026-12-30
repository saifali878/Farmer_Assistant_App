import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/expense_service.dart';
import '../../services/database_service.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please login again.')));
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: DatabaseService().getFarms(user.uid),
      builder: (context, farmSnapshot) {
        if (farmSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final farms = farmSnapshot.data?.docs ?? [];

        return _ExpenseContent(
          uid: user.uid,
          farms: farms,
        );
      },
    );
  }
}

class _ExpenseContent extends StatelessWidget {
  final String uid;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> farms;

  const _ExpenseContent({required this.uid, required this.farms});

  @override
  Widget build(BuildContext context) {
    final service = ExpenseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Management',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showExpenseForm(context),
        backgroundColor: const Color(0xFF1F6B45),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.getExpenses(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
                child: Text(
                    'Unable to load expenses. Please check your connection and permissions.'));
          }

          final expenses = snapshot.data?.docs ?? [];
          final total = expenses.fold<double>(
            0,
            (totalAmount, doc) =>
                totalAmount + ((doc.data()['amount'] as num?)?.toDouble() ?? 0),
          );

          final month = DateTime.now();
          final monthlyTotal = expenses.where((doc) {
            final value = doc.data()['date'];
            final date = value is Timestamp ? value.toDate() : DateTime.now();
            return date.month == month.month && date.year == month.year;
          }).fold<double>(
            0,
            (totalAmount, doc) =>
                totalAmount + ((doc.data()['amount'] as num?)?.toDouble() ?? 0),
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/expenses_farm_banner.jpg',
                  height: 155,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1F6B45), Color(0xFF39865B)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Expenses',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 7),
                    Text(
                      'Rs. ${total.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 29,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 18),
                    const Divider(color: Colors.white30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('This month',
                            style: TextStyle(color: Colors.white70)),
                        Text(
                          'Rs. ${monthlyTotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 17),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Expense History',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  Text('${expenses.length} records',
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              if (expenses.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18)),
                  child: const Column(
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 48, color: Color(0xFF1F6B45)),
                      SizedBox(height: 12),
                      Text('No expenses yet',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 5),
                      Text('Tap Add Expense to record your first farm expense.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54)),
                    ],
                  ),
                )
              else
                ...expenses.map((doc) {
                  final data = doc.data();
                  final amount = (data['amount'] as num?)?.toDouble() ?? 0;
                  final dateValue = data['date'];
                  final date = dateValue is Timestamp
                      ? dateValue.toDate()
                      : DateTime.now();
                  final category = data['category']?.toString() ?? 'Other';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Builder(
                          builder: (context) {
                            final categoryLower = category.toLowerCase();
                            String? image;

                            if (categoryLower.contains('fertilizer')) {
                              image = 'assets/images/expense_fertilizer.jpg';
                            } else if (categoryLower.contains('seed')) {
                              image = 'assets/images/expense_seeds.jpg';
                            } else if (categoryLower.contains('machinery')) {
                              image = 'assets/images/expense_machinery.jpg';
                            }

                            if (image == null) {
                              return CircleAvatar(
                                backgroundColor: const Color(0xFFEAF3EC),
                                child: Icon(_categoryIcon(category),
                                    color: const Color(0xFF1F6B45)),
                              );
                            }

                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                image,
                                width: 58,
                                height: 58,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return CircleAvatar(
                                    backgroundColor: const Color(0xFFEAF3EC),
                                    child: Icon(_categoryIcon(category),
                                        color: const Color(0xFF1F6B45)),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(data['title']?.toString() ?? 'Expense',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('${data['farmName'] ?? 'Farm'} • $category',
                                  style: const TextStyle(
                                      color: Colors.black54, fontSize: 11)),
                              Text('${date.day}/${date.month}/${date.year}',
                                  style: const TextStyle(
                                      color: Colors.black45, fontSize: 11)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Rs. ${amount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1F6B45))),
                            PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showExpenseForm(context,
                                      expenseId: doc.id, data: data);
                                } else if (value == 'delete') {
                                  _confirmDelete(context, service, doc.id);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                    value: 'edit', child: Text('Edit')),
                                PopupMenuItem(
                                    value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  void _showExpenseForm(BuildContext context,
      {String? expenseId, Map<String, dynamic>? data}) {
    if (farms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please add a farm before recording expenses.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => _ExpenseFormDialog(
        uid: uid,
        farms: farms,
        expenseId: expenseId,
        existing: data,
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, ExpenseService service, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: const Text('This expense record will be permanently deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await service.deleteExpense(uid: uid, expenseId: id);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not delete expense.')));
        }
      }
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Fertilizer':
        return Icons.grass;
      case 'Seeds':
        return Icons.spa;
      case 'Pesticides':
        return Icons.shield_outlined;
      case 'Labour':
        return Icons.people_outline;
      case 'Fuel':
        return Icons.local_gas_station;
      case 'Irrigation':
        return Icons.water_drop_outlined;
      case 'Machinery':
        return Icons.agriculture;
      default:
        return Icons.receipt_long;
    }
  }
}

class _ExpenseFormDialog extends StatefulWidget {
  final String uid;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> farms;
  final String? expenseId;
  final Map<String, dynamic>? existing;

  const _ExpenseFormDialog({
    required this.uid,
    required this.farms,
    this.expenseId,
    this.existing,
  });

  @override
  State<_ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<_ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _notes = TextEditingController();

  static const categories = [
    'Fertilizer',
    'Seeds',
    'Pesticides',
    'Labour',
    'Fuel',
    'Irrigation',
    'Machinery',
    'Transport',
    'Other',
  ];

  String? farmId;
  String category = 'Fertilizer';
  DateTime date = DateTime.now();
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final data = widget.existing;
    if (data != null) {
      _title.text = data['title']?.toString() ?? '';
      _amount.text = (data['amount'] ?? '').toString();
      _notes.text = data['notes']?.toString() ?? '';
      category =
          categories.contains(data['category']) ? data['category'] : 'Other';
      farmId = widget.farms.any((farm) => farm.id == data['farmId'])
          ? data['farmId'] as String
          : widget.farms.first.id;
      final value = data['date'];
      if (value is Timestamp) date = value.toDate();
    } else {
      farmId = widget.farms.first.id;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => saving = true);
    final selectedFarm = widget.farms.firstWhere((farm) => farm.id == farmId);
    final farmName = selectedFarm.data()['name']?.toString() ?? 'Farm';
    final service = ExpenseService();

    try {
      final amount = double.parse(_amount.text.trim());

      if (widget.expenseId == null) {
        await service.addExpense(
          uid: widget.uid,
          farmId: farmId!,
          farmName: farmName,
          title: _title.text,
          category: category,
          amount: amount,
          date: date,
          notes: _notes.text,
        );
      } else {
        await service.updateExpense(
          uid: widget.uid,
          expenseId: widget.expenseId!,
          farmId: farmId!,
          farmName: farmName,
          title: _title.text,
          category: category,
          amount: amount,
          date: date,
          notes: _notes.text,
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Unable to save expense. Check your connection and try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.expenseId == null ? 'Add Expense' : 'Edit Expense'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: farmId,
                  decoration: const InputDecoration(
                      labelText: 'Select Farm', border: OutlineInputBorder()),
                  items: widget.farms.map((farm) {
                    return DropdownMenuItem(
                      value: farm.id,
                      child: Text(farm.data()['name']?.toString() ?? 'Farm'),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => farmId = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                      labelText: 'Expense Title',
                      hintText: 'e.g. Wheat fertilizer',
                      border: OutlineInputBorder()),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter expense title'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(
                      labelText: 'Category', border: OutlineInputBorder()),
                  items: categories
                      .map((item) =>
                          DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => category = value ?? 'Other'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amount,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Amount (PKR)',
                      prefixText: 'Rs. ',
                      border: OutlineInputBorder()),
                  validator: (value) {
                    final amount = double.tryParse(value?.trim() ?? '');
                    if (amount == null || amount <= 0) {
                      return 'Enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Expense Date'),
                  subtitle: Text('${date.day}/${date.month}/${date.year}'),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => date = picked);
                  },
                ),
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(
          onPressed: saving ? null : _save,
          child: saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save'),
        ),
      ],
    );
  }
}
