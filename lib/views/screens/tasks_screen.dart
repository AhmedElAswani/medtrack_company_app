import 'package:material_ui/material_ui.dart';

import '../../controllers/customer_controller.dart';
import '../../controllers/representative_controller.dart';
import '../../controllers/task_controller.dart';
import '../../controllers/medicine_controller.dart';
import '../../models/task_record.dart';
import '../../theme/app_colors.dart';
import '../widgets/management_components.dart';
import 'task_form_dialog.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    required this.controller,
    required this.customerController,
    required this.representativeController,
    required this.medicineController,
  });

  final TaskController controller;
  final CustomerController customerController;
  final RepresentativeController representativeController;
  final MedicineController medicineController;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late final TextEditingController _searchController;

  TaskController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: _controller.query);
    if (_controller.usesApi) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.load();
        widget.medicineController.load();
      });
    }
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
        key: const ValueKey('section-tasks'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Text(
            'Assign and track field activities',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('task-search'),
            controller: _searchController,
            onChanged: _controller.setQuery,
            decoration: InputDecoration(
              hintText: 'Search tasks, customers, or representatives...',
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
          _TaskFilters(
            selected: _controller.filter,
            onSelected: _controller.setFilter,
          ),
          const SizedBox(height: 12),
          if (_controller.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_controller.error != null)
            _ApiErrorState(
              message: _controller.error!,
              onRetry: _controller.load,
            )
          else ...[
            if (_controller.pageRecords.isEmpty)
              _EmptyTasks(
                onClear: () {
                  _searchController.clear();
                  _controller.setQuery('');
                  _controller.setFilter(TaskFilter.all);
                },
              )
            else
              for (final task in _controller.pageRecords)
                _TaskCard(
                  key: ValueKey('task-${task.id}'),
                  task: task,
                  customerName: _controller.customerName(task),
                  representativeName: _controller.representativeName(task),
                  onEdit: () => _editTask(task),
                  onToggleComplete: () => _toggleComplete(task),
                  onArchive: () => _archiveTask(task),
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
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                key: const ValueKey('create-task'),
                onPressed: _createTask,
                icon: const Icon(Icons.add_task_rounded),
                label: const Text('Create Task'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _createTask() async {
    final record = await showDialog<TaskRecord>(
      context: context,
      builder: (_) => TaskFormDialog(
        customers: widget.customerController.records,
        representatives: widget.representativeController.records,
        medicines: widget.medicineController.records,
        apiMode: _controller.usesApi,
      ),
    );
    if (record == null || !mounted) {
      return;
    }
    final created = await _controller.create(record);
    if (!created) {
      _showMessage(_controller.error ?? 'Task could not be created.');
      return;
    }
    _searchController.clear();
    _controller.setQuery('');
    _controller.setFilter(TaskFilter.all);
    _showMessage(
      'Task assigned to ${widget.representativeController.recordById(record.representativeId).name}.',
    );
  }

  Future<void> _editTask(TaskRecord task) async {
    final updated = await showDialog<TaskRecord>(
      context: context,
      builder: (_) => TaskFormDialog(
        customers: widget.customerController.records,
        representatives: widget.representativeController.records,
        initialRecord: task,
        medicines: widget.medicineController.records,
        apiMode: _controller.usesApi,
      ),
    );
    if (updated == null || !mounted) {
      return;
    }
    final saved = await _controller.updateTask(updated);
    if (!saved) {
      _showMessage(_controller.error ?? 'Task could not be updated.');
      return;
    }
    _showMessage('Task details updated.');
  }

  void _toggleComplete(TaskRecord task) {
    if (_controller.usesApi) {
      _showMessage('Task completion is managed through representative visits.');
      return;
    }
    _controller.setCompleted(
      task.id,
      isCompleted: task.status != TaskStatus.completed,
    );
  }

  Future<void> _archiveTask(TaskRecord task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive task?'),
        content: Text(
          '${task.medicine} for ${_controller.customerName(task)} will be removed from the task list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    if (!_controller.usesApi) {
      _controller.archive(task.id);
      _showMessage('Task archived.');
      return;
    }
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final formKey = GlobalKey<FormState>();
        final reasonController = TextEditingController();
        return AlertDialog(
          title: const Text('Cancellation reason'),
          content: Form(
            key: formKey,
            child: TextFormField(
              key: const ValueKey('task-cancel-reason'),
              controller: reasonController,
              decoration: const InputDecoration(labelText: 'Reason'),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Enter a cancellation reason'
                  : null,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                Navigator.pop(dialogContext, reasonController.text.trim());
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
    if (reason == null || !mounted) {
      return;
    }
    final cancelled = await _controller.cancelTask(task, reason: reason);
    _showMessage(
      cancelled
          ? 'Task cancelled.'
          : (_controller.error ?? 'Task could not be cancelled.'),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TaskFilters extends StatelessWidget {
  const _TaskFilters({required this.selected, required this.onSelected});

  final TaskFilter selected;
  final ValueChanged<TaskFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      children: [
        for (final filter in TaskFilter.values)
          ChoiceChip(
            key: ValueKey('task-filter-${filter.name}'),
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
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    super.key,
    required this.task,
    required this.customerName,
    required this.representativeName,
    required this.onEdit,
    required this.onToggleComplete,
    required this.onArchive,
  });

  final TaskRecord task;
  final String customerName;
  final String representativeName;
  final VoidCallback onEdit;
  final VoidCallback onToggleComplete;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final dueDate = MaterialLocalizations.of(context)
        .formatMediumDate(task.dueDate);
    return Card(
      key: ValueKey('task-card-${task.id}'),
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 11, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task.medicine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (task.status != TaskStatus.cancelled)
                  PopupMenuButton<String>(
                    key: ValueKey('task-actions-${task.id}'),
                    tooltip: 'Task actions',
                    onSelected: (action) {
                      if (action == 'edit') {
                        onEdit();
                      } else if (action == 'toggle') {
                        onToggleComplete();
                      } else if (action == 'archive') {
                        onArchive();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          task.status == TaskStatus.completed
                              ? 'Mark pending'
                              : 'Mark completed',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'archive',
                        child: Text('Archive'),
                      ),
                    ],
                  ),
              ],
            ),
            Text(
              customerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 15,
                  color: AppColors.green,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    representativeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.navy, fontSize: 11),
                  ),
                ),
                Text(
                  dueDate,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            _TaskStatusChip(status: task.status),
          ],
        ),
      ),
    );
  }
}

class _TaskStatusChip extends StatelessWidget {
  const _TaskStatusChip({required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (status) {
      TaskStatus.pending => (
        'Pending',
        AppColors.deepGreen,
        AppColors.paleMint,
      ),
      TaskStatus.overdue => (
        'Overdue',
        const Color(0xFFB54708),
        const Color(0xFFFFF1E7),
      ),
      TaskStatus.completed => (
        'Completed',
        AppColors.secondaryText,
        AppColors.canvas,
      ),
      TaskStatus.cancelled => (
        'Cancelled',
        AppColors.secondaryText,
        AppColors.canvas,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ApiErrorState extends StatelessWidget {
  const _ApiErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          const Icon(
            Icons.assignment_outlined,
            color: AppColors.secondaryText,
            size: 36,
          ),
          const SizedBox(height: 8),
          const Text('No tasks match your filters.'),
          TextButton(onPressed: onClear, child: const Text('Clear filters')),
        ],
      ),
    );
  }
}
