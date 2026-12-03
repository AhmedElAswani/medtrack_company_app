import 'package:material_ui/material_ui.dart';

import '../../controllers/settings_controller.dart';
import '../../theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onSignOut,
  });

  final SettingsController controller;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => ListView(
        key: const ValueKey('section-settings'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 26),
        children: [
          Text(
            'Manage your company preferences',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 13),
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
          _SettingsSection(
            title: 'Company Information',
            icon: Icons.apartment_rounded,
            child: Column(
              children: [
                _InformationRow(
                  label: 'Company',
                  value: controller.companyName,
                  keyName: 'company-setting-name',
                ),
                _InformationRow(
                  label: 'Contact Email',
                  value: controller.contactEmail,
                  keyName: 'company-setting-email',
                ),
                _InformationRow(
                  label: 'Phone',
                  value: controller.contactPhone,
                  keyName: 'company-setting-phone',
                ),
                _InformationRow(
                  label: 'Address',
                  value: controller.address,
                  keyName: 'company-setting-address',
                ),
                _InformationRow(
                  label: 'License',
                  value: controller.licenseNumber,
                  keyName: 'company-setting-license',
                ),
                _InformationRow(
                  label: 'Time Zone',
                  value: controller.timeZoneId,
                  keyName: 'company-setting-time-zone',
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const ValueKey('edit-company-information'),
                    onPressed: () => _editCompanyInformation(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Edit Company Information'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSection(
            title: 'Preferences',
            icon: Icons.tune_rounded,
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('setting-language'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.language_rounded,
                    color: AppColors.green,
                  ),
                  title: const Text('Language'),
                  subtitle: Text(controller.language),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _selectOption(
                    context,
                    title: 'Language Preference',
                    options: const ['English', 'Arabic', 'French'],
                    onSelected: (value) async {
                      final success = await controller.updateLanguage(value);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Language preference saved.'
                                : 'Language preference could not be saved.',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  key: const ValueKey('email-notifications-setting'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Email Notifications',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Receive important company updates by email.',
                    style: TextStyle(fontSize: 10),
                  ),
                  value: controller.emailNotifications,
                  activeTrackColor: AppColors.green,
                  onChanged: (value) async {
                    final success = await controller.updateEmailNotifications(
                      value,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Notification preference saved.'
                              : 'Preference could not be saved.',
                        ),
                      ),
                    );
                  },
                ),
                if (controller.twoFactorEnabled)
                  ListTile(
                    key: const ValueKey('regenerate-recovery-codes'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.key_outlined,
                      color: AppColors.green,
                    ),
                    title: const Text('Regenerate Recovery Codes'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _regenerateRecoveryCodes(context),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  key: const ValueKey('task-reminders-setting'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Task Reminders',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Get notified about due and overdue tasks.',
                    style: TextStyle(fontSize: 10),
                  ),
                  value: controller.taskReminders,
                  activeTrackColor: AppColors.green,
                  onChanged: (value) async {
                    final success = await controller.updateTaskNotifications(
                      value,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Task reminder preference saved.'
                              : 'Preference could not be saved.',
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('setting-report-format'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.file_download_outlined,
                    color: AppColors.green,
                  ),
                  title: const Text('Download Format'),
                  subtitle: Text(controller.reportFormat),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _selectOption(
                    context,
                    title: 'Report Download Format',
                    options: const ['PDF', 'CSV', 'Excel'],
                    onSelected: (value) async {
                      final success = await controller.updateReportFormat(
                        value,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Report format saved.'
                                : 'Report format could not be saved.',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SettingsSection(
            title: 'Security',
            icon: Icons.shield_outlined,
            child: Column(
              children: [
                SwitchListTile(
                  key: const ValueKey('two-factor-setting'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Two-Factor Authentication',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    controller.twoFactorEnabled
                        ? 'Two-factor verification is enabled.'
                        : 'Add an extra layer of account security.',
                    style: const TextStyle(fontSize: 10),
                  ),
                  value: controller.twoFactorEnabled,
                  activeTrackColor: AppColors.green,
                  onChanged: (enabled) {
                    if (enabled) {
                      _enableTwoFactor(context);
                    } else {
                      _disableTwoFactor(context);
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('change-password'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.green,
                  ),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _changePassword(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            key: const ValueKey('settings-logout'),
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.red,
              side: const BorderSide(color: AppColors.red),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editCompanyInformation(BuildContext context) async {
    final information = await showDialog<_CompanyInformation>(
      context: context,
      builder: (_) => _CompanyInformationDialog(
        name: controller.companyName,
        email: controller.contactEmail,
        phone: controller.contactPhone,
        address: controller.address,
        licenseNumber: controller.licenseNumber,
        timeZoneId: controller.timeZoneId,
      ),
    );
    if (information == null) {
      return;
    }
    final success = await controller.updateCompanyProfile(
      name: information.name,
      contactEmail: information.email,
      contactPhone: information.phone,
      address: information.address,
      licenseNumber: information.licenseNumber,
      timeZoneId: information.timeZoneId,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Company information saved.'
              : 'Company information could not be saved.',
        ),
      ),
    );
  }

  Future<void> _selectOption(
    BuildContext context, {
    required String title,
    required List<String> options,
    required ValueChanged<String> onSelected,
  }) async {
    final selection = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(title),
        children: [
          for (final option in options)
            SimpleDialogOption(
              key: ValueKey('option-${option.toLowerCase()}'),
              onPressed: () => Navigator.pop(dialogContext, option),
              child: Text(option),
            ),
        ],
      ),
    );
    if (selection != null) {
      onSelected(selection);
    }
  }

  Future<void> _changePassword(BuildContext context) async {
    final values = await showDialog<_PasswordChangeValues>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (values == null || !context.mounted) return;
    final success = await controller.changePassword(
      currentPassword: values.currentPassword,
      newPassword: values.newPassword,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Password changed successfully.'
              : 'Password could not be changed.',
        ),
      ),
    );
  }

  Future<void> _enableTwoFactor(BuildContext context) async {
    final enrollment = await controller.enrollTwoFactor();
    if (enrollment == null || !context.mounted) return;
    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _TwoFactorCodeDialog(
        title: 'Enable Two-Factor Authentication',
        secret: enrollment['secret'] as String?,
        otpauthUri: enrollment['otpauthUri'] as String?,
      ),
    );
    if (code == null || !context.mounted) return;
    final recoveryCodes = await controller.verifyTwoFactor(code);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          recoveryCodes != null
              ? 'Two-factor authentication enabled.'
              : 'Two-factor verification failed.',
        ),
      ),
    );
    if (recoveryCodes != null && recoveryCodes.isNotEmpty && context.mounted) {
      await _showRecoveryCodes(context, recoveryCodes);
    }
  }

  Future<void> _regenerateRecoveryCodes(BuildContext context) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) =>
          const _TwoFactorCodeDialog(title: 'Regenerate Recovery Codes'),
    );
    if (code == null || !context.mounted) return;
    final recoveryCodes = await controller.regenerateTwoFactorRecoveryCodes(
      code,
    );
    if (!context.mounted) return;
    if (recoveryCodes == null || recoveryCodes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recovery codes could not be regenerated.'),
        ),
      );
      return;
    }
    await _showRecoveryCodes(context, recoveryCodes);
  }

  Future<void> _showRecoveryCodes(
    BuildContext context,
    List<String> recoveryCodes,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Save your recovery codes'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Each code works once. Store these somewhere safe; they will not be shown again.',
            ),
            const SizedBox(height: 12),
            SelectableText(recoveryCodes.join('\n')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _disableTwoFactor(BuildContext context) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _TwoFactorCodeDialog(
        title: 'Disable Two-Factor Authentication',
      ),
    );
    if (code == null || !context.mounted) return;
    final success = await controller.disableTwoFactor(code);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Two-factor authentication disabled.'
              : 'Two-factor code was invalid.',
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will return to the sign-in screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-settings-logout'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onSignOut?.call();
    }
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _InformationRow extends StatelessWidget {
  const _InformationRow({
    required this.label,
    required this.value,
    required this.keyName,
  });

  final String label;
  final String value;
  final String keyName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              key: ValueKey(keyName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompanyInformation {
  const _CompanyInformation({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.licenseNumber,
    required this.timeZoneId,
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final String licenseNumber;
  final String timeZoneId;
}

class _CompanyInformationDialog extends StatefulWidget {
  const _CompanyInformationDialog({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.licenseNumber,
    required this.timeZoneId,
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final String licenseNumber;
  final String timeZoneId;

  @override
  State<_CompanyInformationDialog> createState() =>
      _CompanyInformationDialogState();
}

class _CompanyInformationDialogState extends State<_CompanyInformationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _licenseController;
  late final TextEditingController _timeZoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);
    _addressController = TextEditingController(text: widget.address);
    _licenseController = TextEditingController(text: widget.licenseNumber);
    _timeZoneController = TextEditingController(text: widget.timeZoneId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _licenseController.dispose();
    _timeZoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Company Information'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('company-name-input'),
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Company Name'),
                  validator: _required,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('company-email-input'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Contact Email'),
                  validator: _emailValidator,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('company-phone-input'),
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  validator: _required,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('company-address-input'),
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('company-license-input'),
                  controller: _licenseController,
                  decoration: const InputDecoration(
                    labelText: 'License Number',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('company-time-zone-input'),
                  controller: _timeZoneController,
                  decoration: const InputDecoration(
                    labelText: 'Time Zone ID',
                    hintText: 'e.g. Africa/Cairo',
                  ),
                  validator: _required,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('save-company-information'),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) {
              return;
            }
            Navigator.pop(
              context,
              _CompanyInformation(
                name: _nameController.text.trim(),
                email: _emailController.text.trim(),
                phone: _phoneController.text.trim(),
                address: _addressController.text.trim(),
                licenseNumber: _licenseController.text.trim(),
                timeZoneId: _timeZoneController.text.trim(),
              ),
            );
          },
          child: const Text('Save Changes'),
        ),
      ],
    );
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'This field is required' : null;

  String? _emailValidator(String? value) {
    if (_required(value) != null) {
      return 'Enter an email address';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }
}

class _PasswordChangeValues {
  const _PasswordChangeValues({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}

class _TwoFactorCodeDialog extends StatefulWidget {
  const _TwoFactorCodeDialog({
    required this.title,
    this.secret,
    this.otpauthUri,
  });

  final String title;
  final String? secret;
  final String? otpauthUri;

  @override
  State<_TwoFactorCodeDialog> createState() => _TwoFactorCodeDialogState();
}

class _TwoFactorCodeDialogState extends State<_TwoFactorCodeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.secret != null) ...[
                const Text('Authenticator secret'),
                const SizedBox(height: 4),
                SelectableText(
                  widget.secret!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
              ],
              if (widget.otpauthUri != null)
                Text(
                  widget.otpauthUri!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10),
                ),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('two-factor-code'),
                controller: _codeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '6-digit authenticator code',
                ),
                validator: (value) => (value ?? '').trim().length == 6
                    ? null
                    : 'Enter a 6-digit code',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.pop(context, _codeController.text.trim());
          },
          child: const Text('Verify'),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _passwordField(
                  key: const ValueKey('current-password'),
                  controller: _currentController,
                  label: 'Current Password',
                  validator: (value) => (value ?? '').isEmpty
                      ? 'Enter your current password'
                      : null,
                ),
                const SizedBox(height: 10),
                _passwordField(
                  key: const ValueKey('new-password'),
                  controller: _newController,
                  label: 'New Password',
                  validator: (value) {
                    if ((value ?? '').length < 8) {
                      return 'Use at least 8 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                _passwordField(
                  key: const ValueKey('confirm-password'),
                  controller: _confirmController,
                  label: 'Confirm New Password',
                  validator: (value) {
                    if (value != _newController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('save-password'),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) {
              return;
            }
            Navigator.pop(
              context,
              _PasswordChangeValues(
                currentPassword: _currentController.text,
                newPassword: _newController.text,
              ),
            );
          },
          child: const Text('Update Password'),
        ),
      ],
    );
  }

  Widget _passwordField({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(labelText: label),
      validator: validator,
    );
  }
}
