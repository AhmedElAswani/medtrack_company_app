import 'package:material_ui/material_ui.dart';

import '../../controllers/customer_controller.dart';
import '../../models/customer_record.dart';
import '../../models/directory_filter.dart';
import '../../theme/app_colors.dart';
import '../widgets/management_components.dart';
import 'customer_form_dialog.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({
    super.key,
    required this.controller,
    required this.onOpenDetails,
  });

  final CustomerController controller;
  final ValueChanged<CustomerRecord> onOpenDetails;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  late final TextEditingController _searchController;

  CustomerController get _controller => widget.controller;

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
            'Manage your customer network',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('customer-search'),
            controller: _searchController,
            onChanged: _controller.setQuery,
            decoration: InputDecoration(
              hintText: 'Search customers...',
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
            _EmptyCustomers(
              onClear: () {
                _searchController.clear();
                _controller.setQuery('');
                _controller.setFilter(DirectoryFilter.all);
              },
            )
          else
            for (final record in _controller.pageRecords)
              _CustomerListCard(
                key: ValueKey('customer-${record.id}'),
                record: record,
                onTap: () => widget.onOpenDetails(record),
                onEdit: () => _editRecord(record),
                onViewLocation: () => widget.onOpenDetails(record),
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
              key: const ValueKey('add-customer'),
              onPressed: _addRecord,
              icon: const Icon(Icons.add_business_rounded),
              label: const Text('Add Customer'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addRecord() async {
    final record = await showDialog<CustomerRecord>(
      context: context,
      builder: (_) => CustomerFormDialog(apiMode: _controller.usesApi),
    );
    if (record == null || !mounted) {
      return;
    }
    final created = await _controller.createApi(record);
    _showMessage(
      created
          ? '${record.name} added to customers.'
          : (_controller.error ?? 'Customer could not be added.'),
    );
  }

  Future<void> _editRecord(CustomerRecord record) async {
    final updated = await showDialog<CustomerRecord>(
      context: context,
      builder: (_) => CustomerFormDialog(
        initialRecord: record,
        apiMode: _controller.usesApi,
      ),
    );
    if (updated == null || !mounted) {
      return;
    }
    final saved = await _controller.updateApi(updated);
    _showMessage(
      saved
          ? 'Customer details updated.'
          : (_controller.error ?? 'Customer could not be updated.'),
    );
  }

  Future<void> _archiveRecord(CustomerRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive customer?'),
        content: Text('${record.name} will be removed from the customer list.'),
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
    final deactivated = await _controller.deactivateApi(record);
    _showMessage(
      deactivated
          ? '${record.name} deactivated.'
          : (_controller.error ?? 'Customer could not be deactivated.'),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _CustomerListCard extends StatelessWidget {
  const _CustomerListCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onEdit,
    required this.onViewLocation,
    required this.onArchive,
  });

  final CustomerRecord record;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onViewLocation;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.apartment_rounded, color: AppColors.green),
        ),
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
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                record.city,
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
          key: ValueKey('customer-actions-${record.id}'),
          tooltip: 'Customer actions',
          onSelected: (action) {
            if (action == 'edit') {
              onEdit();
            } else if (action == 'location') {
              onViewLocation();
            } else if (action == 'archive') {
              onArchive();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'location', child: Text('View location')),
            PopupMenuItem(value: 'archive', child: Text('Archive')),
          ],
        ),
      ),
    );
  }
}

class _EmptyCustomers extends StatelessWidget {
  const _EmptyCustomers({required this.onClear});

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
          const Text('No customers match your search.'),
          TextButton(onPressed: onClear, child: const Text('Clear filters')),
        ],
      ),
    );
  }
}
