import 'package:material_ui/material_ui.dart';

import '../../models/app_section.dart';
import '../../theme/app_colors.dart';

class SectionPlaceholderScreen extends StatelessWidget {
  const SectionPlaceholderScreen({super.key, required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: ValueKey('section-${section.name}'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: AppColors.mint,
                shape: BoxShape.circle,
              ),
              child: Icon(section.icon, color: AppColors.green, size: 38),
            ),
            const SizedBox(height: 18),
            Text(
              section.label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your MedTrack workspace for ${section.label.toLowerCase()}.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}
