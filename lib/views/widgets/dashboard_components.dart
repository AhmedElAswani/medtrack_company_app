import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class DashboardMetricCard extends StatelessWidget {
  const DashboardMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    required this.iconColor,
    this.compact = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 6 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: compact ? 22 : 32,
              height: compact ? 22 : 32,
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Icon(icon, size: compact ? 13 : 17, color: iconColor),
            ),
            SizedBox(height: compact ? 5 : 7),
            Text(
              value,
              style:
                  (compact
                          ? Theme.of(context).textTheme.titleMedium
                          : Theme.of(context).textTheme.titleLarge)
                      ?.copyWith(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
            ),
            SizedBox(height: compact ? 3 : 4),
            Text(
              label,
              maxLines: compact ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.secondaryText,
                fontSize: compact ? 8 : 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardStatusLegendRow extends StatelessWidget {
  const DashboardStatusLegendRow({
    super.key,
    required this.label,
    required this.value,
    required this.percent,
    required this.color,
    this.compact = false,
  });

  final String label;
  final int value;
  final int percent;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: compact ? 6 : 8,
            height: compact ? 6 : 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: compact ? 3 : 7),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.secondaryText,
                fontSize: compact ? 7 : null,
              ),
            ),
          ),
          Text(
            '$percent%',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.navy,
              fontSize: compact ? 7 : null,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 5),
            Text(
              '($value)',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.secondaryText),
            ),
          ],
        ],
      ),
    );
  }
}

class DashboardQuickAction extends StatelessWidget {
  const DashboardQuickAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.compact = false,
    this.vertical = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool compact;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: compact ? 9 : 11, fontWeight: FontWeight.w600),
    );
    final buttonStyle = OutlinedButton.styleFrom(
      foregroundColor: AppColors.deepGreen,
      backgroundColor: AppColors.paleMint,
      side: BorderSide.none,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 9,
        vertical: compact ? 8 : 11,
      ),
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    );

    if (vertical) {
      return OutlinedButton(
        key: ValueKey(
          'quick-action-${label.toLowerCase().replaceAll(' ', '-')}',
        ),
        onPressed: onPressed,
        style: buttonStyle.copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14),
            const SizedBox(height: 2),
            labelText,
          ],
        ),
      );
    }

    return OutlinedButton.icon(
      key: ValueKey('quick-action-${label.toLowerCase().replaceAll(' ', '-')}'),
      onPressed: onPressed,
      icon: Icon(icon, size: compact ? 14 : 17),
      label: labelText,
      style: buttonStyle,
    );
  }
}
