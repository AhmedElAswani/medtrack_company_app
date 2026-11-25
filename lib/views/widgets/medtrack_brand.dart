import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class MedTrackBrand extends StatelessWidget {
  const MedTrackBrand({super.key, this.inverse = false, this.compact = false});

  final bool inverse;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final foreground = inverse ? AppColors.white : AppColors.deepGreen;
    final markColor = inverse ? AppColors.white : AppColors.green;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _BrandMark(color: markColor, size: compact ? 26 : 42),
        SizedBox(width: compact ? 6 : 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'MedTrack',
              style: TextStyle(
                color: foreground,
                fontSize: compact ? 16 : 23,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: -0.5,
              ),
            ),
            if (!compact)
              Text(
                'Manage. Monitor. Grow.',
                style: TextStyle(
                  color: foreground.withValues(alpha: 0.76),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.add_rounded, size: size, color: color),
          Positioned(
            right: 0,
            top: 0,
            child: Icon(Icons.eco_rounded, size: size * 0.48, color: color),
          ),
        ],
      ),
    );
  }
}
