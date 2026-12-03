import 'package:material_ui/material_ui.dart';

import '../../controllers/customer_controller.dart';
import '../../controllers/representative_controller.dart';
import '../../controllers/visit_controller.dart';
import '../../models/company_repository_dtos.dart';
import '../../theme/app_colors.dart';
import '../widgets/management_components.dart';

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({
    super.key,
    required this.controller,
    required this.representativeController,
    required this.customerController,
  });

  final VisitController controller;
  final RepresentativeController representativeController;
  final CustomerController customerController;

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ListView(
        key: const ValueKey('section-visits'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Text(
            'Company visit history',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Review completed, abandoned, and in-progress visits.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
          ),
          const SizedBox(height: 12),
          _filters(),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('visit-date-filter'),
            onPressed: _selectDateRange,
            icon: const Icon(Icons.date_range_rounded),
            label: Text(_dateRangeLabel()),
          ),
          if (controller.startDate != null || controller.endDate != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => controller.setDateRange(),
                child: const Text('Clear date range'),
              ),
            ),
          const SizedBox(height: 8),
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (controller.error != null)
            _ErrorState(message: controller.error!, onRetry: controller.load)
          else if (controller.records.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 38),
              child: Center(
                child: Text(
                  'No visits match the selected filters.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
            )
          else
            for (final visit in controller.records)
              _VisitCard(
                key: ValueKey('visit-${visit.id}'),
                visit: visit,
                onTap: () => _showDetails(visit),
              ),
          if (controller.pageCount > 1)
            DirectoryPagination(
              rangeStart: controller.rangeStart,
              rangeEnd: controller.rangeEnd,
              total: controller.totalCount,
              currentPage: controller.currentPage,
              pageCount: controller.pageCount,
              onPageChanged: controller.goToPage,
            ),
        ],
      ),
    );
  }

  Widget _filters() {
    final representatives = widget.representativeController.records;
    final customers = widget.customerController.records;
    return Column(
      children: [
        DropdownButtonFormField<String?>(
          key: const ValueKey('visit-representative-filter'),
          initialValue: widget.controller.representativeId,
          decoration: const InputDecoration(labelText: 'Representative'),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('All representatives'),
            ),
            for (final representative in representatives)
              DropdownMenuItem<String?>(
                value: representative.id,
                child: Text(representative.name),
              ),
          ],
          onChanged: widget.controller.setRepresentative,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int?>(
          key: const ValueKey('visit-client-filter'),
          initialValue: widget.controller.clientId,
          decoration: const InputDecoration(labelText: 'Client'),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('All clients'),
            ),
            for (final customer in customers)
              DropdownMenuItem<int?>(
                value: int.tryParse(customer.id),
                child: Text(customer.name),
              ),
          ],
          onChanged: widget.controller.setClient,
        ),
      ],
    );
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: widget.controller.startDate == null
          ? null
          : DateTimeRange(
              start: widget.controller.startDate!,
              end: widget.controller.endDate ?? widget.controller.startDate!,
            ),
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 2),
      helpText: 'Filter visits by start date',
    );
    if (range != null) {
      await widget.controller.setDateRange(start: range.start, end: range.end);
    }
  }

  String _dateRangeLabel() {
    final start = widget.controller.startDate;
    final end = widget.controller.endDate;
    if (start == null || end == null) return 'Filter by visit date';
    final localizations = MaterialLocalizations.of(context);
    return '${localizations.formatShortDate(start)} - ${localizations.formatShortDate(end)}';
  }

  Future<void> _showDetails(VisitDto visit) async {
    final details = await widget.controller.getDetails(visit.id);
    if (!mounted) return;
    if (details == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.controller.error ?? 'Visit details could not be loaded.',
          ),
        ),
      );
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: ValueKey('visit-details-${details.id}'),
        title: const Text('Visit details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detail('Representative', details.representativeName),
            _detail('Client', details.clientName),
            _detail(
              'Started',
              MaterialLocalizations.of(dialogContext)
                  .formatFullDate(details.startedAt.toLocal()),
            ),
            _detail('Status', details.status),
            if (details.durationMinutes != null)
              _detail('Duration', '${details.durationMinutes} minutes'),
            if (details.abandonReason?.isNotEmpty == true)
              _detail('Abandon reason', details.abandonReason!),
          ],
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

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text('$label: $value'),
  );
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({super.key, required this.visit, required this.onTap});

  final VisitDto visit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        key: ValueKey('visit-record-${visit.id}'),
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: AppColors.paleMint,
          child: Icon(Icons.location_on_outlined, color: AppColors.green),
        ),
        title: Text(
          visit.clientName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          '${visit.representativeName} · ${MaterialLocalizations.of(context).formatShortDate(visit.startedAt.toLocal())}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              visit.status,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (visit.durationMinutes != null)
              Text(
                '${visit.durationMinutes} min',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 10,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        const Icon(Icons.cloud_off_outlined, size: 36),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}
