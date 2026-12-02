import 'package:material_ui/material_ui.dart';

import '../../models/representative_record.dart';
import '../../theme/app_colors.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/management_components.dart';

class RepresentativeDetailsScreen extends StatefulWidget {
  const RepresentativeDetailsScreen({
    super.key,
    required this.record,
    required this.onEdit,
    required this.onArchive,
  });

  final RepresentativeRecord record;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  @override
  State<RepresentativeDetailsScreen> createState() =>
      _RepresentativeDetailsScreenState();
}

class _RepresentativeDetailsScreenState
    extends State<RepresentativeDetailsScreen> {
  bool _showPerformance = false;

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
          _PerformanceDetails(record: record)
        else
          _OverviewDetails(record: record),
      ],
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
  const _PerformanceDetails({required this.record});

  final RepresentativeRecord record;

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
