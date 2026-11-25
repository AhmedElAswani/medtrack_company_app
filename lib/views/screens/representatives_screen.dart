import 'package:material_ui/material_ui.dart';

import '../../controllers/representative_controller.dart';
import '../../models/directory_filter.dart';
import '../../models/representative_record.dart';
import '../../theme/app_colors.dart';
import '../widgets/management_components.dart';
import 'representative_form_dialog.dart';

class RepresentativesScreen extends StatefulWidget {
  const RepresentativesScreen({
    super.key,
    required this.controller,
    required this.onOpenDetails,
  });

  final RepresentativeController controller;
  final ValueChanged<RepresentativeRecord> onOpenDetails;

  @override
  State<RepresentativesScreen> createState() => _RepresentativesScreenState();
}

class _RepresentativesScreenState extends State<RepresentativesScreen> {
  late final TextEditingController _searchController;

  RepresentativeController get _controller => widget.controller;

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
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Text(
            'Manage your field team',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('representative-search'),
            controller: _searchController,
            onChanged: _controller.setQuery,
            decoration: InputDecoration(
              hintText: 'Search representatives...',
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
          DirectoryFilterChips(
            selected: _controller.filter,
            onSelected: _controller.setFilter,
          ),
          const SizedBox(height: 12),
          if (_controller.pageRecords.isEmpty)
            _EmptyDirectory(
              message: 'No representatives match your search.',
              onClear: () {
                _searchController.clear();
                _controller.setQuery('');
                _controller.setFilter(DirectoryFilter.all);
              },
            )
          else
            for (final record in _controller.pageRecords)
              _RepresentativeListCard(
                key: ValueKey('representative-${record.id}'),
                record: record,
                onTap: () => widget.onOpenDetails(record),
                onEdit: () => _editRecord(record),
                onArchive: () => _archiveRecord(record),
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
              key: const ValueKey('add-representative'),
              onPressed: _addRecord,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Add Representative'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addRecord() async {
    final record = await showDialog<RepresentativeRecord>(
      context: context,
      builder: (_) => const RepresentativeFormDialog(),
    );
    if (record == null || !mounted) {
      return;
    }
    _controller.add(record);
    _showMessage('${record.name} added to representatives.');
  }

  Future<void> _editRecord(RepresentativeRecord record) async {
    final updated = await showDialog<RepresentativeRecord>(
      context: context,
      builder: (_) => RepresentativeFormDialog(initialRecord: record),
    );
    if (updated == null || !mounted) {
      return;
    }
    _controller.update(updated);
    _showMessage('Representative details updated.');
  }

  Future<void> _archiveRecord(RepresentativeRecord record) async {
    final confirmed = await _confirmArchive(record.name);
    if (confirmed != true || !mounted) {
      return;
    }
    _controller.archive(record.id);
    _showMessage('${record.name} archived.');
  }

  Future<bool?> _confirmArchive(String name) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive representative?'),
        content: Text(
          '$name will be removed from the active representative list.',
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
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _RepresentativeListCard extends StatelessWidget {
  const _RepresentativeListCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onEdit,
    required this.onArchive,
  });

  final RepresentativeRecord record;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        leading: PersonAvatar(name: record.name, radius: 21),
        title: Text(
          record.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${record.city} · ${record.successRate}% Success',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 5),
              RecordStatusChip(isActive: record.isActive),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          key: ValueKey('representative-actions-${record.id}'),
          tooltip: 'Representative actions',
          onSelected: (action) {
            if (action == 'edit') {
              onEdit();
            } else if (action == 'archive') {
              onArchive();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'archive', child: Text('Archive')),
          ],
        ),
      ),
    );
  }
}

class _EmptyDirectory extends StatelessWidget {
  const _EmptyDirectory({required this.message, required this.onClear});

  final String message;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: AppColors.secondaryText,
            size: 36,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onClear, child: const Text('Clear filters')),
        ],
      ),
    );
  }
}
