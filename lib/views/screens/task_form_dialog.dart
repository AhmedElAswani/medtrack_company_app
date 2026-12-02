import 'package:material_ui/material_ui.dart';

import '../../models/customer_record.dart';
import '../../models/representative_record.dart';
import '../../models/task_record.dart';
import '../../models/company_repository_dtos.dart';
import '../../theme/app_colors.dart';

class TaskFormDialog extends StatefulWidget {
  const TaskFormDialog({
    super.key,
    required this.customers,
    required this.representatives,
    this.medicines = const [],
    this.apiMode = false,
    this.initialRecord,
  });

  final List<CustomerRecord> customers;
  final List<RepresentativeRecord> representatives;
  final List<MedicineDto> medicines;
  final bool apiMode;
  final TaskRecord? initialRecord;

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _medicineController;
  String? _customerId;
  String? _representativeId;
  int? _medicineId;
  late DateTime _dueDate;

  bool get _isEditing => widget.initialRecord != null;

  List<CustomerRecord> get _customerOptions => widget.customers
      .where(
        (record) =>
            !record.archived || record.id == widget.initialRecord?.customerId,
      )
      .toList(growable: false);

  List<RepresentativeRecord> get _representativeOptions => widget
      .representatives
      .where(
        (record) =>
            !record.archived ||
            record.id == widget.initialRecord?.representativeId,
      )
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    final record = widget.initialRecord;
    _medicineController = TextEditingController(text: record?.medicine ?? '');
    _customerId = record?.customerId;
    _representativeId = record?.representativeId;
    _medicineId = record?.medicineIds.isNotEmpty == true
        ? record!.medicineIds.first
        : null;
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
                  initialValue: _customerId,
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                  items: [
                    for (final customer in _customerOptions)
                      DropdownMenuItem(
                        value: customer.id,
                        child: Text(customer.name),
                      ),
                  ],
                  validator: _requiredSelection,
                  onChanged: (value) => _customerId = value,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const ValueKey('task-representative'),
                  initialValue: _representativeId,
                  decoration: const InputDecoration(
                    labelText: 'Representative',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  items: [
                    for (final representative in _representativeOptions)
                      DropdownMenuItem(
                        value: representative.id,
                        child: Text(representative.name),
                      ),
                  ],
                  validator: _requiredSelection,
                  onChanged: (value) => _representativeId = value,
                ),
                const SizedBox(height: 12),
                if (widget.apiMode)
                  DropdownButtonFormField<int>(
                    key: const ValueKey('task-medicine'),
                    initialValue: _medicineId,
                    decoration: const InputDecoration(
                      labelText: 'Medicine',
                      prefixIcon: Icon(Icons.medication_outlined),
                    ),
                    items: [
                      for (final medicine in widget.medicines)
                        if (medicine.isActive)
                          DropdownMenuItem(
                            value: medicine.id,
                            child: Text(medicine.name),
                          ),
                    ],
                    validator: _requiredSelectionInt,
                    onChanged: (value) => _medicineId = value,
                  )
                else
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

  String? _requiredSelection(String? value) {
    return value == null ? 'Select an option' : null;
  }

  String? _requiredText(String? value) {
    return (value ?? '').trim().isEmpty ? 'This field is required' : null;
  }

  String? _requiredSelectionInt(int? value) {
    return value == null ? 'Select a medicine' : null;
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
        customerId: _customerId!,
        representativeId: _representativeId!,
        medicine: widget.apiMode
            ? widget.medicines
                      .where((medicine) => medicine.id == _medicineId)
                      .map((medicine) => medicine.name)
                      .firstOrNull ??
                  ''
            : _medicineController.text.trim(),
        dueDate: _dueDate,
        isCompleted: record?.isCompleted ?? false,
        medicineIds: _medicineId == null ? const [] : [_medicineId!],
      ),
    );
  }
}
