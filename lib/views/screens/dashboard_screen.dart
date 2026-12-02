import 'package:material_ui/material_ui.dart';

import '../../controllers/notification_controller.dart';
import '../../controllers/performance_controller.dart';
import '../../controllers/representative_controller.dart';
import '../../controllers/task_controller.dart';
import '../../controllers/dashboard_controller.dart';
import '../../models/app_section.dart';
import '../../models/company_notification.dart';
import '../../models/dashboard_snapshot.dart';
import '../../theme/app_colors.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/dashboard_components.dart';
import '../../repositories/company_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigate,
    required this.representativeController,
    required this.taskController,
    required this.performanceController,
    required this.notificationController,
    this.companyRepository,
  });

  final ValueChanged<AppSection> onNavigate;
  final RepresentativeController representativeController;
  final TaskController taskController;
  final PerformanceController performanceController;
  final NotificationController notificationController;
  final CompanyRepository? companyRepository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DashboardController(
      representativeController: widget.representativeController,
      taskController: widget.taskController,
      performanceController: widget.performanceController,
      companyRepository: widget.companyRepository,
    );
    if (widget.companyRepository != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _controller,
        widget.representativeController,
        widget.taskController,
        widget.performanceController,
        widget.notificationController,
      ]),
      builder: (context, _) =>
          _buildDashboard(context, _controller.snapshot, _recentActivities),
    );
  }

  List<CompanyNotification> get _recentActivities {
    final activities = widget.notificationController.records.toList()
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
    return activities.take(3).toList(growable: false);
  }

  Widget _buildDashboard(
    BuildContext context,
    DashboardSnapshot snapshot,
    List<CompanyNotification> activities,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.maxWidth - 32;
        final useCompactLayout = contentWidth >= 320;
        final columnCount = contentWidth >= 320 ? 4 : 2;
        final compactKpis = columnCount == 4;
        final cardWidth = (contentWidth - (columnCount - 1) * 10) / columnCount;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _buildGreeting(context),
            const SizedBox(height: 16),
            if (_controller.isLoading)
              const LinearProgressIndicator()
            else if (_controller.error != null)
              Card(
                child: ListTile(
                  title: Text(_controller.error!),
                  trailing: TextButton(
                    onPressed: _controller.load,
                    child: const Text('Retry'),
                  ),
                ),
              ),
            GridView.count(
              crossAxisCount: columnCount,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: cardWidth / (compactKpis ? 90 : 116),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                DashboardMetricCard(
                  key: const ValueKey('dashboard-kpi-representatives'),
                  label: compactKpis && contentWidth < 400
                      ? 'Reps'
                      : 'Representatives',
                  value: '${snapshot.representativeCount}',
                  icon: Icons.groups_rounded,
                  tint: AppColors.mint,
                  iconColor: AppColors.green,
                  compact: compactKpis,
                ),
                DashboardMetricCard(
                  key: const ValueKey('dashboard-kpi-tasks'),
                  label: 'Tasks',
                  value: '${snapshot.taskCount}',
                  icon: Icons.assignment_turned_in_rounded,
                  tint: const Color(0xFFE5F3FF),
                  iconColor: AppColors.blue,
                  compact: compactKpis,
                ),
                DashboardMetricCard(
                  key: const ValueKey('dashboard-kpi-completed-visits'),
                  label: 'Completed Visits',
                  value: '${snapshot.completedVisitCount}',
                  icon: Icons.check_circle_rounded,
                  tint: AppColors.paleMint,
                  iconColor: AppColors.green,
                  compact: compactKpis,
                ),
                DashboardMetricCard(
                  key: const ValueKey('dashboard-kpi-pending-tasks'),
                  label: 'Pending Tasks',
                  value: '${snapshot.pendingTaskCount}',
                  icon: Icons.schedule_rounded,
                  tint: const Color(0xFFFFF3DF),
                  iconColor: AppColors.orange,
                  compact: compactKpis,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildPerformanceCard(context, snapshot),
            const SizedBox(height: 14),
            _buildStatusAndActions(
              context,
              snapshot,
              useCompactLayout: useCompactLayout,
              denseLayout: contentWidth < 400,
            ),
            const SizedBox(height: 14),
            _buildRecentActivities(context, activities),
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
                widget.representativeController.usesApi
                    ? 'Company Dashboard'
                    : 'ABC Pharma 👋',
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
    final change = snapshot.performanceChange;
    final changeColor = change > 0
        ? AppColors.green
        : change < 0
        ? AppColors.red
        : AppColors.secondaryText;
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
                    color: change < 0
                        ? AppColors.red.withValues(alpha: 0.1)
                        : AppColors.paleMint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        change > 0
                            ? Icons.arrow_upward_rounded
                            : change < 0
                            ? Icons.arrow_downward_rounded
                            : Icons.remove_rounded,
                        color: changeColor,
                        size: 12,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${change.abs()}%',
                        style: TextStyle(
                          color: changeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
    DashboardSnapshot snapshot, {
    required bool compact,
    required bool dense,
  }) {
    final total =
        snapshot.completedTaskCount +
        snapshot.pendingStatusCount +
        snapshot.overdueTaskCount;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(
          dense
              ? 6
              : compact
              ? 12
              : 16,
        ),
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
            SizedBox(
              height: dense
                  ? 4
                  : compact
                  ? 8
                  : 12,
            ),
            Row(
              children: [
                TaskStatusDonut(
                  total: total,
                  completed: snapshot.completedTaskCount,
                  pending: snapshot.pendingStatusCount,
                  overdue: snapshot.overdueTaskCount,
                  size: dense
                      ? 60
                      : compact
                      ? 82
                      : 112,
                ),
                SizedBox(
                  width: dense
                      ? 4
                      : compact
                      ? 8
                      : 14,
                ),
                Expanded(
                  child: Column(
                    children: [
                      DashboardStatusLegendRow(
                        label: 'Completed',
                        value: snapshot.completedTaskCount,
                        percent: _percent(snapshot.completedTaskCount, total),
                        color: AppColors.green,
                        compact: dense,
                      ),
                      DashboardStatusLegendRow(
                        label: 'Pending',
                        value: snapshot.pendingStatusCount,
                        percent: _percent(snapshot.pendingStatusCount, total),
                        color: AppColors.blue,
                        compact: dense,
                      ),
                      DashboardStatusLegendRow(
                        label: 'Overdue',
                        value: snapshot.overdueTaskCount,
                        percent: _percent(snapshot.overdueTaskCount, total),
                        color: AppColors.orange,
                        compact: dense,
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

  Widget _buildStatusAndActions(
    BuildContext context,
    DashboardSnapshot snapshot, {
    required bool useCompactLayout,
    required bool denseLayout,
  }) {
    if (!useCompactLayout) {
      return Column(
        children: [
          _buildTaskStatusCard(context, snapshot, compact: false, dense: false),
          const SizedBox(height: 12),
          _buildQuickActionsCard(context, dense: false),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildTaskStatusCard(
            context,
            snapshot,
            compact: true,
            dense: denseLayout,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: _buildQuickActionsCard(context, dense: denseLayout)),
      ],
    );
  }

  Widget _buildQuickActionsCard(BuildContext context, {required bool dense}) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(dense ? 6 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            _buildQuickActions(context),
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
      ('Customers', Icons.business_outlined, AppSection.customers),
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
                  compact: true,
                  vertical: buttonWidth < 90,
                  onPressed: () => widget.onNavigate(section),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRecentActivities(
    BuildContext context,
    List<CompanyNotification> activities,
  ) {
    return Card(
      key: const ValueKey('dashboard-recent-activities'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activities',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            if (activities.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No recent activities.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              )
            else
              for (final activity in activities)
                _RecentActivityRow(activity: activity),
          ],
        ),
      ),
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
      await _controller.load();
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

class _RecentActivityRow extends StatelessWidget {
  const _RecentActivityRow({required this.activity});

  final CompanyNotification activity;

  @override
  Widget build(BuildContext context) {
    final isTask = activity.category == NotificationCategory.tasks;
    final age = DateTime.now().difference(activity.createdAt);
    final timeLabel = age.inHours < 24
        ? '${age.inHours} hr ago'
        : MaterialLocalizations.of(context).formatShortDate(activity.createdAt);
    final color = isTask ? AppColors.blue : AppColors.green;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: isTask ? const Color(0xFFE5F3FF) : AppColors.paleMint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isTask
                  ? Icons.assignment_outlined
                  : Icons.notifications_none_rounded,
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  activity.message,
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
          const SizedBox(width: 8),
          Text(
            timeLabel,
            style: const TextStyle(color: AppColors.secondaryText, fontSize: 9),
          ),
        ],
      ),
    );
  }
}
