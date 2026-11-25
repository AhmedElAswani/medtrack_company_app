import 'package:material_ui/material_ui.dart';

import '../../models/directory_filter.dart';
import '../../theme/app_colors.dart';

class DirectoryFilterChips extends StatelessWidget {
  const DirectoryFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final DirectoryFilter selected;
  final ValueChanged<DirectoryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final filter in DirectoryFilter.values)
          ChoiceChip(
            key: ValueKey('filter-${filter.name}'),
            label: Text(
              filter.name[0].toUpperCase() + filter.name.substring(1),
            ),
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

class DirectoryPagination extends StatelessWidget {
  const DirectoryPagination({
    super.key,
    required this.rangeStart,
    required this.rangeEnd,
    required this.total,
    required this.currentPage,
    required this.pageCount,
    required this.onPageChanged,
  });

  final int rangeStart;
  final int rangeEnd;
  final int total;
  final int currentPage;
  final int pageCount;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Showing $rangeStart-$rangeEnd of $total',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.secondaryText),
          ),
        ),
        IconButton(
          key: const ValueKey('previous-page'),
          tooltip: 'Previous page',
          onPressed: currentPage > 0
              ? () => onPageChanged(currentPage - 1)
              : null,
          icon: const Icon(Icons.chevron_left_rounded),
          visualDensity: VisualDensity.compact,
        ),
        Text(
          '${currentPage + 1} / $pageCount',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
        ),
        IconButton(
          key: const ValueKey('next-page'),
          tooltip: 'Next page',
          onPressed: currentPage + 1 < pageCount
              ? () => onPageChanged(currentPage + 1)
              : null,
          icon: const Icon(Icons.chevron_right_rounded),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class RecordStatusChip extends StatelessWidget {
  const RecordStatusChip({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.green : AppColors.secondaryText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? AppColors.paleMint : AppColors.canvas,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.name, this.radius = 22});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.mint,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.deepGreen,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.62,
        ),
      ),
    );
  }
}

class CustomerMapPreview extends StatelessWidget {
  const CustomerMapPreview({super.key, required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 172,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: const _LocalMapPainter()),
            Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.2),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.green,
                  size: 25,
                ),
              ),
            ),
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  address,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalMapPainter extends CustomPainter {
  const _LocalMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEAF2F1),
    );
    final parkPaint = Paint()..color = const Color(0xFFCDEBDD);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.05,
          size.height * 0.1,
          size.width * 0.27,
          size.height * 0.23,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.68,
          size.height * 0.67,
          size.width * 0.24,
          size.height * 0.2,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    final roadPaint = Paint()
      ..color = AppColors.white
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final roads = [
      Path()
        ..moveTo(size.width * 0.12, size.height * 0.98)
        ..lineTo(size.width * 0.46, 0)
        ..lineTo(size.width * 0.56, -10),
      Path()
        ..moveTo(-10, size.height * 0.4)
        ..lineTo(size.width * 0.48, size.height * 0.52)
        ..lineTo(size.width + 10, size.height * 0.33),
      Path()
        ..moveTo(size.width * 0.58, size.height + 8)
        ..lineTo(size.width * 0.72, size.height * 0.53)
        ..lineTo(size.width + 10, size.height * 0.16),
    ];
    for (final road in roads) {
      canvas.drawPath(road, roadPaint);
    }

    final streetPaint = Paint()
      ..color = const Color(0xFFD8E5E5)
      ..strokeWidth = 1.4;
    for (var index = 0; index < 5; index++) {
      final y = size.height * (0.12 + index * 0.19);
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 14), streetPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LocalMapPainter oldDelegate) => false;
}
