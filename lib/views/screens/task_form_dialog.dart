import 'package:material_ui/material_ui.dart';

import '../../models/customer_record.dart';
import '../../models/representative_record.dart';
import '../../models/task_record.dart';
import '../../theme/app_colors.dart';

class TaskFormDialog extends StatefulWidget {
  const TaskFormDialog({
    super.key,
    required this.customers,
    required this.representatives,
    this.initialRecord,
  });

  final List<CustomerRecord> customers;
  final List<RepresentativeRecord> representatives;
  final TaskRecord? initialRecord;

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _medicineController;
  String? _customerName;
  String? _representativeName;
  late DateTime _dueDate;

  bool get _isEditing => widget.initialRecord != null;

  List<String> get _customerNames => _includeCurrent(
    widget.customers.map((record) => record.name),
    widget.initialRecord?.customerName,
  );

  List<String> get _representativeNames => _includeCurrent(
    widget.representatives.map((record) => record.name),
    widget.initialRecord?.representativeName,
  );

  @override
  void initState() {
    super.initState();
    final record = widget.initialRecord;
    _medicineController = TextEditingController(text: record?.medicine ?? '');
    _customerName = record?.customerName;
    _representativeName = record?.representativeName;
    _dueDate = record?.dueDate ?? DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _medicineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Task' : 'Create Task'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  key: const ValueKey('task-customer'),
                  initialValue: _customerName,
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                  items: [
                    for (final name in _customerNames)
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  validator: _requiredSelection,
                  onChanged: (value) => _customerName = value,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const ValueKey('task-representative'),
                  initialValue: _representativeName,
                  decoration: const InputDecoration(
                    labelText: 'Representative',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  items: [
                    for (final name in _representativeNames)
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  validator: _requiredSelection,
                  onChanged: (value) => _representativeName = value,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('task-medicine'),
                  controller: _medicineController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Medicine',
                    prefixIcon: Icon(Icons.medication_outlined),
                  ),
                  validator: _requiredText,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Due Date',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('task-due-date'),
                      onPressed: _chooseDueDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 16),
                      label: Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(_dueDate),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('save-task'),
          onPressed: _save,
          child: Text(_isEditing ? 'Save Changes' : 'Create Task'),
        ),
      ],
    );
  }

  List<String> _includeCurrent(Iterable<String> names, String? currentName) {
    final values = names.toSet().toList(growable: true);
    if (currentName != null && !values.contains(currentName)) {
      values.add(currentName);
    }
    return values;
  }

  String? _requiredText(String? value) {
    return (value ?? '').trim().isEmpty ? 'This field is required' : null;
  }

  String? _requiredSelection(String? value) {
    return value == null ? 'Select an option' : null;
  }

  Future<void> _chooseDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(() => _dueDate = date);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final record = widget.initialRecord;
    Navigator.pop(
      context,
      TaskRecord(
        id: record?.id ?? '',
        customerName: _customerName!,
        representativeName: _representativeName!,
        medicine: _medicineController.text.trim(),
        dueDate: _dueDate,
        isCompleted: record?.isCompleted ?? false,
      ),
    );
  }
}
