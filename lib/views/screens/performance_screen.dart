import 'package:material_ui/material_ui.dart';

import '../../controllers/performance_controller.dart';
import '../../models/performance_entry.dart';
import '../../theme/app_colors.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/management_components.dart';

class PerformanceScreen extends StatelessWidget {
  const PerformanceScreen({super.key, required this.controller});

  final PerformanceController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ListView(
        key: const ValueKey('section-performance'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Text(
            'Team Performance',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Track visits, ratings, and on-time activity.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 12),
          if (controller.isLoading)
            const LinearProgressIndicator()
          else if (controller.error != null)
            Card(
              child: ListTile(
                title: Text(controller.error!),
                trailing: TextButton(
                  onPressed: controller.load,
                  child: const Text('Retry'),
                ),
              ),
            ),
          _DateRangeButton(controller: controller),
          const SizedBox(height: 12),
          _TeamPerformanceCard(controller: controller),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Average Rating',
                  value: controller.averageRating.toStringAsFixed(1),
                  suffix: '/ 5',
                  icon: Icons.star_outline_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricCard(
                  label: 'Total Visits',
                  value: '${controller.totalVisits}',
                  suffix: '',
                  icon: Icons.assignment_turned_in_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricCard(
                  label: 'On-Time Rate',
                  value: '${controller.onTimeRate}',
                  suffix: '%',
                  icon: Icons.schedule_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _PerformanceTrendCard(controller: controller),
          const SizedBox(height: 12),
          _TopPerformersCard(performers: controller.topPerformers),
        ],
      ),
    );
  }
}

class _DateRangeButton extends StatelessWidget {
  const _DateRangeButton({required this.controller});

  final PerformanceController controller;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: const ValueKey('performance-date-range'),
      onPressed: () => _selectDateRange(context),
      icon: const Icon(Icons.date_range_rounded, size: 18),
      label: Text(
        '${_formatDate(context, controller.startDate)} - ${_formatDate(context, controller.endDate)}',
      ),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        foregroundColor: AppColors.navy,
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: controller.startDate,
        end: controller.endDate,
      ),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Select analytics date range',
      saveText: 'Apply',
    );
    if (range != null) {
      controller.selectDateRange(range.start, range.end);
      await controller.load();
    }
  }

  String _formatDate(BuildContext context, DateTime date) {
    return MaterialLocalizations.of(context).formatShortDate(date);
  }
}

class _TeamPerformanceCard extends StatelessWidget {
  const _TeamPerformanceCard({required this.controller});

  final PerformanceController controller;

  @override
  Widget build(BuildContext context) {
    final score = (controller.averageRating * 20).round();
    return Card(
      color: AppColors.green,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.insights_rounded, color: AppColors.white),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Team Performance',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Based on ${controller.filteredEntries.length} visit records',
                    style: const TextStyle(
                      color: Color(0xFFD8F3E9),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$score%',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.suffix,
    required this.icon,
  });

  final String label;
  final String value;
  final String suffix;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.green),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (suffix.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      suffix,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 9,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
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

class _PerformanceTrendCard extends StatelessWidget {
  const _PerformanceTrendCard({required this.controller});

  final PerformanceController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 12),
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
            const SizedBox(height: 12),
            PerformanceLineChart(values: controller.trendValues),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _format(context, controller.startDate),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 9,
                  ),
                ),
                Text(
                  _format(context, controller.endDate),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _format(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(context).formatShortDate(date);
}

class _TopPerformersCard extends StatelessWidget {
  const _TopPerformersCard({required this.performers});

  final List<RepresentativePerformance> performers;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Representatives',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
            if (performers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Center(
                  child: Text(
                    'No performance data in this date range.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ),
              )
            else
              for (var index = 0; index < performers.length; index++)
                _PerformerRow(
                  key: ValueKey(
                    'top-performer-${performers[index].representativeName}',
                  ),
                  rank: index + 1,
                  performer: performers[index],
                ),
          ],
        ),
      ),
    );
  }
}

class _PerformerRow extends StatelessWidget {
  const _PerformerRow({super.key, required this.rank, required this.performer});

  final int rank;
  final RepresentativePerformance performer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PersonAvatar(name: performer.representativeName, radius: 17),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  performer.representativeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${performer.totalVisits} visits · ${performer.onTimeRate}% on time',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.star_rounded, color: AppColors.orange, size: 15),
          const SizedBox(width: 3),
          Text(
            performer.averageRating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
