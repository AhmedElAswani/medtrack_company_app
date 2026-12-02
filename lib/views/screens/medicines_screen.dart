import 'package:material_ui/material_ui.dart';

import '../../controllers/medicine_controller.dart';
import '../../models/company_repository_dtos.dart';
import '../../theme/app_colors.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key, required this.controller});

  final MedicineController controller;

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.controller.load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) => ListView(
        key: const ValueKey('section-medicines'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Text(
            'Company medicines',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('medicine-search'),
            onChanged: widget.controller.setQuery,
            decoration: const InputDecoration(
              hintText: 'Search medicines...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.controller.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (widget.controller.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 36),
                  const SizedBox(height: 8),
                  Text(widget.controller.error!, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: widget.controller.load,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (widget.controller.filteredRecords.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 38),
              child: Column(
                children: [
                  Icon(Icons.medication_outlined, size: 36),
                  SizedBox(height: 8),
                  Text('No medicines found.'),
                ],
              ),
            )
          else
            for (final medicine in widget.controller.filteredRecords)
              Card(
                key: ValueKey('medicine-${medicine.id}'),
                margin: const EdgeInsets.only(bottom: 9),
                child: ListTile(
                  title: Text(
                    medicine.name,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    [medicine.strength, medicine.dosageForm]
                        .whereType<String>()
                        .where((value) => value.isNotEmpty)
                        .join(' · '),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        _edit(medicine);
                      } else if (action == 'deactivate') {
                        _deactivate(medicine);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'deactivate',
                        child: Text('Deactivate'),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              key: const ValueKey('add-medicine'),
              onPressed: _add,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Medicine'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _add() async {
    final values = await showDialog<_MedicineFormValues>(
      context: context,
      builder: (_) => const _MedicineFormDialog(),
    );
    if (values == null || !mounted) {
      return;
    }
    final success = await widget.controller.create(
      name: values.name,
      strength: values.strength,
      dosageForm: values.dosageForm,
      description: values.description,
    );
    _showResult(success, 'Medicine added.');
  }

  Future<void> _edit(MedicineDto medicine) async {
    final values = await showDialog<_MedicineFormValues>(
      context: context,
      builder: (_) => _MedicineFormDialog(initial: medicine),
    );
    if (values == null || !mounted) {
      return;
    }
    final success = await widget.controller.update(
      medicine,
      name: values.name,
      strength: values.strength,
      dosageForm: values.dosageForm,
      description: values.description,
    );
    _showResult(success, 'Medicine updated.');
  }

  Future<void> _deactivate(MedicineDto medicine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Deactivate medicine?'),
        content: Text('${medicine.name} will be deactivated.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final success = await widget.controller.deactivate(medicine);
    _showResult(success, 'Medicine deactivated.');
  }

  void _showResult(bool success, String successMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? successMessage
              : (widget.controller.error ?? 'Medicine action failed.'),
        ),
      ),
    );
  }
}

class _MedicineFormValues {
  const _MedicineFormValues({
    required this.name,
    this.strength,
    this.dosageForm,
    this.description,
  });

  final String name;
  final String? strength;
  final String? dosageForm;
  final String? description;
}

class _MedicineFormDialog extends StatefulWidget {
  const _MedicineFormDialog({this.initial});

  final MedicineDto? initial;

  @override
  State<_MedicineFormDialog> createState() => _MedicineFormDialogState();
}

class _MedicineFormDialogState extends State<_MedicineFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _strength;
  late final TextEditingController _dosage;
  late final TextEditingController _description;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.name);
    _strength = TextEditingController(text: widget.initial?.strength);
    _dosage = TextEditingController(text: widget.initial?.dosageForm);
    _description = TextEditingController(text: widget.initial?.description);
  }

  @override
  void dispose() {
    _name.dispose();
    _strength.dispose();
    _dosage.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Add Medicine' : 'Edit Medicine'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('medicine-name'),
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _strength,
                  decoration: const InputDecoration(labelText: 'Strength'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dosage,
                  decoration: const InputDecoration(labelText: 'Dosage form'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Description'),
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
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) {
              return;
            }
            Navigator.pop(
              context,
              _MedicineFormValues(
                name: _name.text.trim(),
                strength: _strength.text.trim().isEmpty
                    ? null
                    : _strength.text.trim(),
                dosageForm: _dosage.text.trim().isEmpty
                    ? null
                    : _dosage.text.trim(),
                description: _description.text.trim().isEmpty
                    ? null
                    : _description.text.trim(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
