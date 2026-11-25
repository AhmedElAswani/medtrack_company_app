import 'package:material_ui/material_ui.dart';

import '../../controllers/report_controller.dart';
import '../../models/visit_report.dart';
import '../../theme/app_colors.dart';
import '../widgets/management_components.dart';
import 'report_details_dialog.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.controller});

  final ReportController controller;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final TextEditingController _searchController;

  ReportController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: _controller.query);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => ListView(
        key: const ValueKey('section-reports'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Text(
            'Review field visit reports',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('report-search'),
            controller: _searchController,
            onChanged: _controller.setQuery,
            decoration: InputDecoration(
              hintText: 'Search reports...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        _controller.setQuery('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          _ReportFilters(
            selected: _controller.filter,
            onSelected: _controller.setFilter,
          ),
          const SizedBox(height: 12),
          if (_controller.pageRecords.isEmpty)
            _EmptyReports(
              onClear: () {
                _searchController.clear();
                _controller.setQuery('');
                _controller.setFilter(ReportFilter.all);
              },
            )
          else
            for (final report in _controller.pageRecords)
              _ReportCard(
                key: ValueKey('report-card-${report.id}'),
                report: report,
                onView: () => _viewReport(report),
              ),
          const SizedBox(height: 6),
          DirectoryPagination(
            rangeStart: _controller.rangeStart,
            rangeEnd: _controller.rangeEnd,
            total: _controller.filteredRecords.length,
            currentPage: _controller.currentPage,
            pageCount: _controller.pageCount,
            onPageChanged: _controller.goToPage,
          ),
        ],
      ),
    );
  }

  Future<void> _viewReport(VisitReport report) async {
    final result = await showDialog<ReportReviewResult>(
      context: context,
      builder: (_) => ReportDetailsDialog(report: report),
    );
    if (result == null || !mounted) {
      return;
    }
    _controller.review(
      report.id,
      result.status,
      revisionNote: result.revisionNote,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.status == ReportStatus.approved
              ? 'Visit report approved.'
              : 'Revision request sent.',
        ),
      ),
    );
  }
}

class _ReportFilters extends StatelessWidget {
  const _ReportFilters({required this.selected, required this.onSelected});

  final ReportFilter selected;
  final ValueChanged<ReportFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      runSpacing: 6,
      children: [
        for (final filter in ReportFilter.values)
          ChoiceChip(
            key: ValueKey('report-filter-${filter.name}'),
            label: Text(filter.label),
            selected: filter == selected,
            onSelected: (_) => onSelected(filter),
            selectedColor: AppColors.mint,
            backgroundColor: AppColors.white,
            side: BorderSide(
              color: filter == selected ? AppColors.mint : AppColors.border,
            ),
            labelStyle: TextStyle(
              color: filter == selected
                  ? AppColors.deepGreen
                  : AppColors.secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({super.key, required this.report, required this.onView});

  final VisitReport report;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: ValueKey('report-record-${report.id}'),
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 12, 13, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.customerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _ReportStatusChip(status: report.status),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              report.representativeName,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              report.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 11,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.green,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(report.visitDate),
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 10,
                    ),
                  ),
                ),
                TextButton.icon(
                  key: ValueKey('view-report-${report.id}'),
                  onPressed: onView,
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('View Details'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportStatusChip extends StatelessWidget {
  const _ReportStatusChip({required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (status) {
      ReportStatus.pending => (AppColors.deepGreen, AppColors.paleMint),
      ReportStatus.approved => (AppColors.green, AppColors.paleMint),
      ReportStatus.needsRevision => (
        const Color(0xFFB54708),
        const Color(0xFFFFF1E7),
      ),
    };
    return Container(
      key: ValueKey('report-status-${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyReports extends StatelessWidget {
  const _EmptyReports({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          const Icon(
            Icons.description_outlined,
            color: AppColors.secondaryText,
            size: 36,
          ),
          const SizedBox(height: 8),
          const Text('No reports match your filters.'),
          TextButton(onPressed: onClear, child: const Text('Clear filters')),
        ],
      ),
    );
  }
}
