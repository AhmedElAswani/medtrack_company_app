import 'package:material_ui/material_ui.dart';

import '../../models/visit_report.dart';
import '../../theme/app_colors.dart';

class ReportReviewResult {
  const ReportReviewResult({
    required this.status,
    this.revisionNote,
    this.score = 5,
    this.comment,
  });

  final ReportStatus status;
  final String? revisionNote;
  final int score;
  final String? comment;
}

class ReportDetailsDialog extends StatefulWidget {
  const ReportDetailsDialog({
    super.key,
    required this.report,
    this.apiMode = false,
  });

  final VisitReport report;
  final bool apiMode;

  @override
  State<ReportDetailsDialog> createState() => _ReportDetailsDialogState();
}

class _ReportDetailsDialogState extends State<ReportDetailsDialog> {
  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    return AlertDialog(
      title: const Text('Visit Report'),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      report.customerName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _ReportStatusChip(status: report.status),
                ],
              ),
              const SizedBox(height: 8),
              _DetailLine(
                label: 'Representative',
                value: report.representativeName,
                icon: Icons.person_outline_rounded,
              ),
              _DetailLine(
                label: 'Visit Date',
                value: MaterialLocalizations.of(context)
                    .formatMediumDate(report.visitDate),
                icon: Icons.calendar_today_outlined,
              ),
              if (widget.apiMode)
                _DetailLine(
                  label: 'Report Version',
                  value: '${report.versionNumber}',
                  icon: Icons.history_rounded,
                ),
              const Divider(height: 20),
              _DetailSection(label: 'Visit Summary', value: report.summary),
              const SizedBox(height: 12),
              _DetailSection(
                label: 'Products Discussed',
                value: report.productsDiscussed,
              ),
              const SizedBox(height: 12),
              _DetailSection(label: 'Next Step', value: report.feedback),
              if (report.notes?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                _DetailSection(label: 'Visit Notes', value: report.notes!),
              ],
              if (report.evaluationScore != null) ...[
                const SizedBox(height: 12),
                _DetailSection(
                  label: 'Evaluation Score',
                  value: '${report.evaluationScore} / 5',
                ),
              ],
              if (report.evaluationComment?.isNotEmpty == true) ...[
                const SizedBox(height: 12),
                _DetailSection(
                  label: 'Evaluation Comment',
                  value: report.evaluationComment!,
                ),
              ],
              if (report.revisionNote != null) ...[
                const SizedBox(height: 12),
                _DetailSection(
                  label: 'Requested Changes',
                  value: report.revisionNote!,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        if (report.status != ReportStatus.needsRevision)
          OutlinedButton(
            key: ValueKey('request-revision-${report.id}'),
            onPressed: _requestRevision,
            child: const Text('Request Edits'),
          ),
        if (report.status != ReportStatus.approved)
          FilledButton(
            key: ValueKey('approve-report-${report.id}'),
            onPressed: _approve,
            child: const Text('Approve'),
          ),
      ],
    );
  }

  Future<void> _approve() async {
    if (!widget.apiMode) {
      Navigator.pop(
        context,
        const ReportReviewResult(status: ReportStatus.approved),
      );
      return;
    }
    final result = await showDialog<ReportReviewResult>(
      context: context,
      builder: (_) => const _ApprovalDialog(),
    );
    if (result != null && mounted) {
      Navigator.pop(context, result);
    }
  }

  Future<void> _requestRevision() async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => const _RevisionNoteDialog(),
    );
    if (note == null || !mounted) {
      return;
    }
    Navigator.pop(
      context,
      ReportReviewResult(
        status: ReportStatus.needsRevision,
        revisionNote: note,
      ),
    );
  }
}

class _ApprovalDialog extends StatefulWidget {
  const _ApprovalDialog();

  @override
  State<_ApprovalDialog> createState() => _ApprovalDialogState();
}

class _ApprovalDialogState extends State<_ApprovalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  int _score = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Approve Visit Report'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _score,
              decoration: const InputDecoration(labelText: 'Evaluation score'),
              items: [
                for (var score = 1; score <= 5; score++)
                  DropdownMenuItem(value: score, child: Text('$score / 5')),
              ],
              onChanged: (value) => setState(() => _score = value ?? _score),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _commentController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Evaluation comment (optional)',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value?.trim().length ?? 0) > 1000
                  ? 'Comment must be at most 1000 characters'
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final comment = _commentController.text.trim();
            Navigator.pop(
              context,
              ReportReviewResult(
                status: ReportStatus.approved,
                score: _score,
                comment: comment.isEmpty ? null : comment,
              ),
            );
          },
          child: const Text('Approve'),
        ),
      ],
    );
  }
}

class _RevisionNoteDialog extends StatefulWidget {
  const _RevisionNoteDialog();

  @override
  State<_RevisionNoteDialog> createState() => _RevisionNoteDialogState();
}

class _RevisionNoteDialogState extends State<_RevisionNoteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Request Report Edits'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('revision-note'),
          controller: _noteController,
          minLines: 3,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Changes requested',
            hintText: 'Describe what should be updated...',
            alignLabelWithHint: true,
          ),
          validator: (value) => (value ?? '').trim().isEmpty
              ? 'Enter the requested changes'
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('submit-revision'),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) {
              return;
            }
            Navigator.pop(context, _noteController.text.trim());
          },
          child: const Text('Send Request'),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.green),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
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
