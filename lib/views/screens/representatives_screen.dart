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
    if (_controller.usesApi) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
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
          if (_controller.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 36),
                  const SizedBox(height: 8),
                  Text(_controller.error!, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: _controller.load,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (_controller.pageRecords.isEmpty)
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
                onResendInvitation: () => _resendInvitation(record),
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
      builder: (_) => RepresentativeFormDialog(apiMode: _controller.usesApi),
    );
    if (record == null || !mounted) {
      return;
    }
    if (_controller.usesApi) {
      final created = await _controller.createApi(
        email: record.email,
        fullName: record.name,
        phoneNumber: record.phone,
      );
      if (!created) {
        _showMessage(_controller.error ?? 'Representative could not be added.');
      } else if (_controller.manualInvitationUrl != null) {
        await _showManualInvitationLink(
          _controller.invitationNotice ??
              'Invitation created. Deliver this link securely.',
          _controller.manualInvitationUrl!,
        );
      } else {
        _showMessage(
          _controller.invitationNotice ??
              'Invitation created for ${record.name}.',
        );
      }
      return;
    }
    _controller.add(record);
    _showMessage('${record.name} added to representatives.');
  }

  Future<void> _resendInvitation(RepresentativeRecord record) async {
    final sent = await _controller.resendInvitationApi(record);
    if (!mounted) return;
    if (!sent) {
      _showMessage(_controller.error ?? 'Invitation could not be resent.');
    } else if (_controller.manualInvitationUrl != null) {
      await _showManualInvitationLink(
        _controller.invitationNotice ?? 'Invitation link is ready.',
        _controller.manualInvitationUrl!,
      );
    } else {
      _showMessage(
        _controller.invitationNotice ?? 'Invitation request completed.',
      );
    }
  }

  Future<void> _showManualInvitationLink(String message, String url) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Invitation created'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 12),
              const Text('Share this one-time link only with the invitee:'),
              const SizedBox(height: 8),
              SelectableText(url),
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

  Future<void> _editRecord(RepresentativeRecord record) async {
    final updated = await showDialog<RepresentativeRecord>(
      context: context,
      builder: (_) => RepresentativeFormDialog(initialRecord: record),
    );
    if (updated == null || !mounted) {
      return;
    }
    final saved = await _controller.updateApi(updated);
    _showMessage(
      saved
          ? 'Representative details updated.'
          : (_controller.error ?? 'Representative could not be updated.'),
    );
  }

  Future<void> _archiveRecord(RepresentativeRecord record) async {
    final confirmed = await _confirmArchive(record.name);
    if (confirmed != true || !mounted) {
      return;
    }
    final deactivated = await _controller.deactivateApi(record);
    _showMessage(
      deactivated
          ? '${record.name} deactivated.'
          : (_controller.error ?? 'Representative could not be deactivated.'),
    );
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
    required this.onResendInvitation,
  });

  final RepresentativeRecord record;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onResendInvitation;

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
                [
                  if (record.city.isNotEmpty) record.city,
                  if (record.successRate == null)
                    'Performance unavailable'
                  else
                    '${record.successRate}% Success',
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 5),
              if (record.invitationPending)
                const Padding(
                  padding: EdgeInsets.only(bottom: 5),
                  child: Text(
                    'Invitation pending',
                    style: TextStyle(
                      color: AppColors.teal,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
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
            } else if (action == 'resend') {
              onResendInvitation();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'archive', child: Text('Archive')),
            if (record.invitationPending)
              const PopupMenuItem(
                value: 'resend',
                child: Text('Resend invitation'),
              ),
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
