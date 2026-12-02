import 'package:material_ui/material_ui.dart';

import '../../controllers/notification_controller.dart';
import '../../models/company_notification.dart';
import '../../theme/app_colors.dart';
import '../widgets/management_components.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.controller});

  final NotificationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ListView(
        key: const ValueKey('section-notifications'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stay up to date',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${controller.unreadCount} unread notifications',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (controller.unreadCount > 0)
                TextButton(
                  key: const ValueKey('mark-all-notifications-read'),
                  onPressed: () => controller.markAllRead(),
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _NotificationFilters(
            selected: controller.filter,
            onSelected: controller.setFilter,
          ),
          const SizedBox(height: 12),
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 38),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (controller.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 38),
              child: Column(
                children: [
                  Text(controller.error!, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: controller.load,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (controller.pageRecords.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 38),
              child: Center(
                child: Text(
                  'No notifications in this filter.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
            )
          else
            for (final notification in controller.pageRecords)
              _NotificationCard(
                key: ValueKey('notification-${notification.id}'),
                notification: notification,
                onMarkRead: () => controller.markRead(notification.id),
              ),
          const SizedBox(height: 6),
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
}

class _NotificationFilters extends StatelessWidget {
  const _NotificationFilters({
    required this.selected,
    required this.onSelected,
  });

  final NotificationFilter selected;
  final ValueChanged<NotificationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      children: [
        for (final filter in NotificationFilter.values)
          ChoiceChip(
            key: ValueKey('notification-filter-${filter.name}'),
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    super.key,
    required this.notification,
    required this.onMarkRead,
  });

  final CompanyNotification notification;
  final VoidCallback onMarkRead;

  @override
  Widget build(BuildContext context) {
    final isTask = notification.category == NotificationCategory.tasks;
    final age = DateTime.now().difference(notification.createdAt);
    final timestamp = age.inMinutes < 60
        ? '${age.inMinutes} min ago'
        : age.inHours < 24
        ? '${age.inHours} hr ago'
        : MaterialLocalizations.of(context)
              .formatMediumDate(notification.createdAt);
    return Card(
      key: ValueKey('notification-card-${notification.id}'),
      margin: const EdgeInsets.only(bottom: 9),
      color: notification.isRead ? AppColors.white : AppColors.paleMint,
      child: ListTile(
        onTap: notification.isRead ? null : onMarkRead,
        contentPadding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isTask ? const Color(0xFFE5F3FF) : AppColors.mint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            isTask ? Icons.assignment_outlined : Icons.info_outline_rounded,
            color: isTask ? AppColors.blue : AppColors.green,
            size: 20,
          ),
        ),
        title: Text(
          notification.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 12,
            fontWeight: notification.isRead ? FontWeight.w600 : FontWeight.w800,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 10,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${notification.category.name == 'tasks' ? 'Task' : 'System'} · $timestamp',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
        trailing: notification.isRead
            ? const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.secondaryText,
                size: 19,
              )
            : IconButton(
                key: ValueKey('mark-notification-read-${notification.id}'),
                tooltip: 'Mark as read',
                onPressed: onMarkRead,
                icon: const Icon(
                  Icons.radio_button_unchecked_rounded,
                  color: AppColors.green,
                  size: 20,
                ),
              ),
      ),
    );
  }
}
