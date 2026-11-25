import 'package:material_ui/material_ui.dart';

import '../../controllers/dashboard_controller.dart';
import '../../models/app_section.dart';
import '../../models/dashboard_snapshot.dart';
import '../../theme/app_colors.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/dashboard_components.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  final ValueChanged<AppSection> onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DashboardController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => _buildDashboard(context, _controller.snapshot),
    );
  }

  Widget _buildDashboard(BuildContext context, DashboardSnapshot snapshot) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.maxWidth - 32;
        final cardWidth = (contentWidth - 12) / 2;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _buildGreeting(context),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: cardWidth / 116,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                DashboardMetricCard(
                  label: 'Representatives',
                  value: '${snapshot.representativeCount}',
                  icon: Icons.groups_rounded,
                  tint: AppColors.mint,
                  iconColor: AppColors.green,
                ),
                DashboardMetricCard(
                  label: 'Tasks',
                  value: '${snapshot.taskCount}',
                  icon: Icons.assignment_turned_in_rounded,
                  tint: const Color(0xFFE5F3FF),
                  iconColor: AppColors.blue,
                ),
                DashboardMetricCard(
                  label: 'Completed Visits',
                  value: '${snapshot.completedVisitCount}',
                  icon: Icons.check_circle_rounded,
                  tint: AppColors.paleMint,
                  iconColor: AppColors.green,
                ),
                DashboardMetricCard(
                  label: 'Pending Tasks',
                  value: '${snapshot.pendingTaskCount}',
                  icon: Icons.schedule_rounded,
                  tint: const Color(0xFFFFF3DF),
                  iconColor: AppColors.orange,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildPerformanceCard(context, snapshot),
            const SizedBox(height: 14),
            _buildTaskStatusCard(context, snapshot),
            const SizedBox(height: 18),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _buildQuickActions(context),
          ],
        );
      },
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning,',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'ABC Pharma 👋',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Here’s your business overview today.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.secondaryText),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey('dashboard-date-filter'),
          onPressed: _selectDate,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.navy,
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.border),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            visualDensity: VisualDensity.compact,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.calendar_today_rounded, size: 14),
              const SizedBox(width: 6),
              Text(
                _formatDate(_controller.selectedDate),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceCard(
    BuildContext context,
    DashboardSnapshot snapshot,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Performance Overview',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paleMint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '+${snapshot.performanceChange}%',
                    style: const TextStyle(
                      color: AppColors.green,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${snapshot.successRate}%',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    'Success Rate',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.secondaryText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            PerformanceLineChart(values: snapshot.performanceTrend),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskStatusCard(
    BuildContext context,
    DashboardSnapshot snapshot,
  ) {
    final total =
        snapshot.completedTaskCount +
        snapshot.pendingStatusCount +
        snapshot.overdueTaskCount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Task Status',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TaskStatusDonut(
                  total: total,
                  completed: snapshot.completedTaskCount,
                  pending: snapshot.pendingStatusCount,
                  overdue: snapshot.overdueTaskCount,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    children: [
                      DashboardStatusLegendRow(
                        label: 'Completed',
                        value: snapshot.completedTaskCount,
                        percent: _percent(snapshot.completedTaskCount, total),
                        color: AppColors.green,
                      ),
                      DashboardStatusLegendRow(
                        label: 'Pending',
                        value: snapshot.pendingStatusCount,
                        percent: _percent(snapshot.pendingStatusCount, total),
                        color: AppColors.blue,
                      ),
                      DashboardStatusLegendRow(
                        label: 'Overdue',
                        value: snapshot.overdueTaskCount,
                        percent: _percent(snapshot.overdueTaskCount, total),
                        color: AppColors.orange,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      ('Add Task', Icons.add_task_rounded, AppSection.tasks),
      ('View Reports', Icons.description_outlined, AppSection.reports),
      ('Manage Reps', Icons.people_outline_rounded, AppSection.representatives),
      ('View Customers', Icons.business_outlined, AppSection.customers),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (label, icon, section) in actions)
              SizedBox(
                width: buttonWidth,
                child: DashboardQuickAction(
                  label: label,
                  icon: icon,
                  onPressed: () => widget.onNavigate(section),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _controller.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Select dashboard date',
    );
    if (date != null) {
      _controller.selectDate(date);
    }
  }

  String _formatDate(DateTime date) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday, $month ${date.day}, ${date.year}';
  }

  int _percent(int value, int total) {
    if (total == 0) {
      return 0;
    }
    return (value * 100 / total).round();
  }
}
