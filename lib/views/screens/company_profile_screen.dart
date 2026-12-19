import 'package:material_ui/material_ui.dart';

import '../../controllers/settings_controller.dart';
import '../../theme/app_colors.dart';

class CompanyProfileScreen extends StatelessWidget {
  const CompanyProfileScreen({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ListView(
        key: const ValueKey('section-companyProfile'),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        children: [
          if (controller.isLoading)
            const LinearProgressIndicator()
          else if (controller.error != null)
            Card(
              child: ListTile(
                title: Text(controller.error!),
                trailing: TextButton(
                  onPressed: controller.load,
                  child: const Text('Retry'),
                ),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
              child: Column(
                children: [
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: const Icon(
                      Icons.apartment_rounded,
                      color: AppColors.green,
                      size: 62,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    controller.companyName,
                    key: const ValueKey('company-profile-name'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.companyStatus,
                    key: const ValueKey('company-profile-status'),
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _ProfileDetail(
                    icon: Icons.schedule_outlined,
                    label: 'Time Zone',
                    value: controller.timeZoneId,
                  ),
                  const Divider(height: 22),
                  _ProfileDetail(
                    icon: Icons.verified_outlined,
                    label: 'Status',
                    value: controller.companyStatus,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.paleMint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: AppColors.green),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
