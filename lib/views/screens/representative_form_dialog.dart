import 'package:material_ui/material_ui.dart';

import '../../models/representative_record.dart';
import '../../theme/app_colors.dart';

class RepresentativeFormDialog extends StatefulWidget {
  const RepresentativeFormDialog({
    super.key,
    this.initialRecord,
    this.requireInitialPassword = false,
  });

  final RepresentativeRecord? initialRecord;
  final bool requireInitialPassword;

  @override
  State<RepresentativeFormDialog> createState() =>
      _RepresentativeFormDialogState();
}

class _RepresentativeFormDialogState extends State<RepresentativeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _cityController;
  late final TextEditingController _passwordController;
  late bool _isActive;

  bool get _isEditing => widget.initialRecord != null;

  @override
  void initState() {
    super.initState();
    final record = widget.initialRecord;
    _nameController = TextEditingController(text: record?.name ?? '');
    _phoneController = TextEditingController(text: record?.phone ?? '');
    _emailController = TextEditingController(text: record?.email ?? '');
    _cityController = TextEditingController(text: record?.city ?? '');
    _passwordController = TextEditingController();
    _isActive = record?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Representative' : 'Add Representative'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(
                  key: const ValueKey('rep-name'),
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline_rounded,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _field(
                  key: const ValueKey('rep-phone'),
                  controller: _phoneController,
                  label: 'Phone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _field(
                  key: const ValueKey('rep-email'),
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 12),
                _field(
                  key: const ValueKey('rep-city'),
                  controller: _cityController,
                  label: 'City',
                  icon: Icons.location_on_outlined,
                  validator: _required,
                ),
                if (!_isEditing && widget.requireInitialPassword) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('rep-password'),
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Initial Password',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                    validator: (value) => (value ?? '').length < 6
                        ? 'Password must be at least 6 characters'
                        : null,
                  ),
                ],
                SwitchListTile(
                  key: const ValueKey('rep-active'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active representative'),
                  value: _isActive,
                  activeTrackColor: AppColors.green,
                  onChanged: (value) => setState(() => _isActive = value),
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
          key: const ValueKey('save-representative'),
          onPressed: _save,
          child: Text(_isEditing ? 'Save Changes' : 'Add Representative'),
        ),
      ],
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: label == 'Email'
          ? TextCapitalization.none
          : TextCapitalization.words,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: validator,
    );
  }

  String? _required(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (_required(value) != null) {
      return 'Enter an email address';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final record = widget.initialRecord;
    Navigator.pop(
      context,
      RepresentativeRecord(
        id: record?.id ?? '',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        city: _cityController.text.trim(),
        isActive: _isActive,
        visits: record?.visits ?? 0,
        successRate: record?.successRate ?? 0,
        rating: record?.rating ?? 0,
        initialPassword: _isEditing ? null : _passwordController.text,
      ),
    );
  }
}
