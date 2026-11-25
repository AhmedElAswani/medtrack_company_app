import 'package:material_ui/material_ui.dart';

import '../../models/app_section.dart';
import '../../theme/app_colors.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.onSelectSection});

  final ValueChanged<AppSection> onSelectSection;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      children: [
        Text(
          'More tools',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 5),
        Text(
          'Manage your company workspace.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 18),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (
                var index = 0;
                index < AppSection.moreOptions.length;
                index++
              ) ...[
                _MoreOptionTile(
                  section: AppSection.moreOptions[index],
                  onTap: () => onSelectSection(AppSection.moreOptions[index]),
                ),
                if (index < AppSection.moreOptions.length - 1)
                  const Divider(height: 1, indent: 56),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MoreOptionTile extends StatelessWidget {
  const _MoreOptionTile({required this.section, required this.onTap});

  final AppSection section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey('more-${section.name}'),
      onTap: onTap,
      leading: Icon(section.icon, color: AppColors.green, size: 21),
      title: Text(
        section.label,
        style: const TextStyle(
          color: AppColors.navy,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.secondaryText,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      minTileHeight: 58,
    );
  }
}
