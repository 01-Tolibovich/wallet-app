import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../db/database_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  bool _isExpense = true;
  DateTime _selectedDate = DateTime.now();
  String _category = 'Еда';

  final List<String> _categories = [
    'Еда',
    'Транспорт',
    'Жильё',
    'Развлечения',
    'Здоровье',
    'Зарплата',
    'Другое',
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final t = Transaction(
      title: _titleController.text,
      amount: double.parse(_amountController.text),
      date: _selectedDate,
      isExpense: _isExpense,
      category: _category,
    );

    await DatabaseHelper.instance.insert(t);
    if (mounted) Navigator.pop(context, true); // true = обновить главный экран
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая транзакция')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Переключатель Доход/Расход
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Расход')),
                  ButtonSegment(value: false, label: Text('Доход')),
                ],
                selected: {_isExpense},
                onSelectionChanged:
                    (set) => setState(() => _isExpense = set.first),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Название'),
                validator: (v) => v!.isEmpty ? 'Введите название' : null,
              ),

              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Сумма'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Введите сумму' : null,
              ),

              DropdownButtonFormField<String>(
                value: _category,
                items:
                    _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                onChanged: (v) => setState(() => _category = v!),
                decoration: const InputDecoration(labelText: 'Категория'),
              ),

              ListTile(
                title: const Text('Дата'),
                subtitle: Text(
                  '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),

              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Сохранить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
