import 'package:material_ui/material_ui.dart';

import '../../controllers/medicine_controller.dart';
import '../../models/company_repository_dtos.dart';
import '../../models/representative_record.dart';
import '../../repositories/company_repository.dart';
import '../../theme/app_colors.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/management_components.dart';

class RepresentativeDetailsScreen extends StatefulWidget {
  const RepresentativeDetailsScreen({
    super.key,
    required this.record,
    required this.onEdit,
    required this.onArchive,
    this.companyRepository,
    this.medicineController,
    this.isApiData = false,
  });

  final RepresentativeRecord record;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final CompanyRepository? companyRepository;
  final MedicineController? medicineController;
  final bool isApiData;

  @override
  State<RepresentativeDetailsScreen> createState() =>
      _RepresentativeDetailsScreenState();
}

class _RepresentativeDetailsScreenState
    extends State<RepresentativeDetailsScreen> {
  bool _showPerformance = false;
  List<RepresentativeMedicineDto> _assignedMedicines = const [];
  bool _isLoadingMedicines = false;
  String? _medicineError;

  @override
  void initState() {
    super.initState();
    _loadAssignedMedicines();
  }

  Future<void> _loadAssignedMedicines() async {
    final repository = widget.companyRepository;
    if (repository == null) return;
    setState(() {
      _isLoadingMedicines = true;
      _medicineError = null;
    });
    try {
      _assignedMedicines = await repository.listRepresentativeMedicines(
        widget.record.id,
      );
    } catch (error) {
      _medicineError = error.toString();
    } finally {
      if (mounted) {
        setState(() => _isLoadingMedicines = false);
      }
    }
  }

  Future<void> _addMedicine() async {
    final repository = widget.companyRepository;
    final medicineController = widget.medicineController;
    if (repository == null || medicineController == null) return;
    await medicineController.load();
    if (!mounted) return;
    if (medicineController.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(medicineController.error!)));
      return;
    }
    final assignedIds = _assignedMedicines
        .map((medicine) => medicine.medicineId)
        .toSet();
    final available = medicineController.records
        .where(
          (medicine) => medicine.isActive && !assignedIds.contains(medicine.id),
        )
        .toList(growable: false);
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No unassigned active medicines found.')),
      );
      return;
    }
    final medicineId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Assign medicine'),
        children: [
          for (final medicine in available)
            SimpleDialogOption(
              key: ValueKey('assign-medicine-${medicine.id}'),
              onPressed: () => Navigator.pop(dialogContext, medicine.id),
              child: Text(
                [medicine.name, medicine.strength, medicine.dosageForm]
                    .whereType<String>()
                    .where((text) => text.isNotEmpty)
                    .join(' · '),
              ),
            ),
        ],
      ),
    );
    if (medicineId == null || !mounted) return;
    try {
      await repository.assignMedicine(widget.record.id, medicineId);
      await _loadAssignedMedicines();
    } catch (error) {
      if (!mounted) return;
      setState(() => _medicineError = error.toString());
    }
  }

  Future<void> _removeMedicine(RepresentativeMedicineDto medicine) async {
    final repository = widget.companyRepository;
    if (repository == null) return;
    try {
      await repository.removeMedicineAssignment(
        widget.record.id,
        medicine.medicineId,
      );
      await _loadAssignedMedicines();
    } catch (error) {
      if (!mounted) return;
      setState(() => _medicineError = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.record;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                PersonAvatar(name: record.name, radius: 39),
                const SizedBox(height: 10),
                Text(
                  record.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Sales Representative',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 8),
                RecordStatusChip(isActive: record.isActive),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('edit-representative-details'),
                        onPressed: widget.onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Edit Profile'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      tooltip: 'Representative options',
                      onSelected: (action) {
                        if (action == 'archive') {
                          widget.onArchive();
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'archive',
                          child: Text('Archive representative'),
                        ),
                      ],
                      child: Container(
                        height: 40,
                        width: 44,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.more_horiz_rounded,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Overview')),
            ButtonSegment(value: true, label: Text('Performance')),
          ],
          selected: {_showPerformance},
          onSelectionChanged: (selection) =>
              setState(() => _showPerformance = selection.first),
          showSelectedIcon: false,
        ),
        const SizedBox(height: 14),
        if (_showPerformance)
          _PerformanceDetails(record: record, isApiData: widget.isApiData)
        else ...[
          _OverviewDetails(record: record),
          if (widget.companyRepository != null) ...[
            const SizedBox(height: 14),
            _MedicineAssignments(
              medicines: _assignedMedicines,
              isLoading: _isLoadingMedicines,
              error: _medicineError,
              onAdd: _addMedicine,
              onRemove: _removeMedicine,
              onRetry: _loadAssignedMedicines,
            ),
          ],
        ],
      ],
    );
  }
}

class _MedicineAssignments extends StatelessWidget {
  const _MedicineAssignments({
    required this.medicines,
    required this.isLoading,
    required this.error,
    required this.onAdd,
    required this.onRemove,
    required this.onRetry,
  });

  final List<RepresentativeMedicineDto> medicines;
  final bool isLoading;
  final String? error;
  final VoidCallback onAdd;
  final ValueChanged<RepresentativeMedicineDto> onRemove;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Assigned Medicines',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('assign-representative-medicine'),
                  tooltip: 'Assign medicine',
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (isLoading)
              const LinearProgressIndicator()
            else if (error != null)
              Row(
                children: [
                  Expanded(child: Text(error!)),
                  TextButton(onPressed: onRetry, child: const Text('Retry')),
                ],
              )
            else if (medicines.isEmpty)
              const Text(
                'No medicines assigned.',
                style: TextStyle(color: AppColors.secondaryText),
              )
            else
              for (final medicine in medicines)
                ListTile(
                  key: ValueKey('assigned-medicine-${medicine.medicineId}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(medicine.name),
                  subtitle: Text(
                    [medicine.strength, medicine.dosageForm]
                        .whereType<String>()
                        .where((text) => text.isNotEmpty)
                        .join(' · '),
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove assignment',
                    onPressed: () => onRemove(medicine),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _OverviewDetails extends StatelessWidget {
  const _OverviewDetails({required this.record});

  final RepresentativeRecord record;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _ContactRow(icon: Icons.phone_outlined, value: record.phone),
                const Divider(height: 22),
                _ContactRow(icon: Icons.email_outlined, value: record.email),
                const Divider(height: 22),
                _ContactRow(
                  icon: Icons.location_on_outlined,
                  value: record.city,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StatisticCard(
                label: 'Visits',
                value: record.visits?.toString() ?? 'Unavailable',
                icon: Icons.assignment_turned_in_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatisticCard(
                label: 'Success Rate',
                value: record.successRate == null
                    ? 'Unavailable'
                    : '${record.successRate}%',
                icon: Icons.check_circle_outline_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatisticCard(
                label: 'Rating',
                value: record.rating?.toStringAsFixed(1) ?? 'Unavailable',
                icon: Icons.star_outline_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PerformanceDetails extends StatelessWidget {
  const _PerformanceDetails({required this.record, required this.isApiData});

  final RepresentativeRecord record;
  final bool isApiData;

  @override
  Widget build(BuildContext context) {
    final trend = [
      42.0,
      49.0,
      46.0,
      57.0,
      54.0,
      62.0,
      60.0,
      71.0,
      68.0,
      (record.successRate ?? 0).toDouble(),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isApiData)
              const Text(
                'Individual daily trend is not provided by the performance API.',
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              )
            else ...[
              Text(
                'Performance Trend',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              PerformanceLineChart(values: trend),
              const SizedBox(height: 14),
            ],
            _ContactRow(
              icon: Icons.check_circle_outline_rounded,
              value: record.successRate == null
                  ? 'Success rate unavailable'
                  : '${record.successRate}% completed visits',
            ),
            const Divider(height: 22),
            _ContactRow(
              icon: Icons.star_outline_rounded,
              value: record.rating == null
                  ? 'Average rating unavailable'
                  : '${record.rating!.toStringAsFixed(1)} average rating',
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.green),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13),
        child: Column(
          children: [
            Icon(icon, color: AppColors.green, size: 20),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
