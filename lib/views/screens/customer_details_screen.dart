import 'package:material_ui/material_ui.dart';

import '../../models/customer_record.dart';
import '../../theme/app_colors.dart';
import '../widgets/management_components.dart';

class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({
    super.key,
    required this.record,
    required this.onEdit,
    required this.onArchive,
  });

  final CustomerRecord record;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  bool _showLocation = false;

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
                Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: AppColors.mint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.apartment_rounded,
                    color: AppColors.green,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  record.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.city,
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
                        key: const ValueKey('edit-customer-details'),
                        onPressed: widget.onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Edit Customer'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      tooltip: 'Customer options',
                      onSelected: (action) {
                        if (action == 'archive') {
                          widget.onArchive();
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'archive',
                          child: Text('Archive customer'),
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
            ButtonSegment(value: false, label: Text('Details')),
            ButtonSegment(value: true, label: Text('Location')),
          ],
          selected: {_showLocation},
          onSelectionChanged: (selection) =>
              setState(() => _showLocation = selection.first),
          showSelectedIcon: false,
        ),
        const SizedBox(height: 14),
        if (_showLocation)
          _LocationDetails(record: record, onOpenMap: _openMap)
        else
          _CustomerContactDetails(record: record),
      ],
    );
  }

  Future<void> _openMap() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Customer Location'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomerMapPreview(address: widget.record.address),
              const SizedBox(height: 10),
              Text(
                '${widget.record.address}, ${widget.record.city}',
                style: const TextStyle(color: AppColors.secondaryText),
              ),
              const SizedBox(height: 8),
              const Text(
                'Map preview is simulated for this prototype.',
                style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _CustomerContactDetails extends StatelessWidget {
  const _CustomerContactDetails({required this.record});

  final CustomerRecord record;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _CustomerInfoRow(
              icon: Icons.location_on_outlined,
              label: 'Address',
              value: record.address,
            ),
            const Divider(height: 22),
            _CustomerInfoRow(
              icon: Icons.phone_outlined,
              label: 'Phone',
              value: record.phone,
            ),
            const Divider(height: 22),
            _CustomerInfoRow(
              icon: Icons.email_outlined,
              label: 'Contact Email',
              value: record.email,
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationDetails extends StatelessWidget {
  const _LocationDetails({required this.record, required this.onOpenMap});

  final CustomerRecord record;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomerMapPreview(address: record.address),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey('view-customer-map'),
            onPressed: onOpenMap,
            icon: const Icon(Icons.map_outlined),
            label: const Text('View on Map'),
          ),
        ),
      ],
    );
  }
}

class _CustomerInfoRow extends StatelessWidget {
  const _CustomerInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppColors.green),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
