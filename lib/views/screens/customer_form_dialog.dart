import 'package:material_ui/material_ui.dart';

import '../../models/customer_record.dart';
import '../../theme/app_colors.dart';

class CustomerFormDialog extends StatefulWidget {
  const CustomerFormDialog({
    super.key,
    this.initialRecord,
    this.apiMode = false,
  });

  final CustomerRecord? initialRecord;
  final bool apiMode;

  @override
  State<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<CustomerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late bool _isActive;

  bool get _isEditing => widget.initialRecord != null;

  @override
  void initState() {
    super.initState();
    final record = widget.initialRecord;
    _nameController = TextEditingController(text: record?.name ?? '');
    _addressController = TextEditingController(text: record?.address ?? '');
    _cityController = TextEditingController(text: record?.city ?? '');
    _phoneController = TextEditingController(text: record?.phone ?? '');
    _emailController = TextEditingController(text: record?.email ?? '');
    _latitudeController = TextEditingController(
      text: record?.latitude?.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: record?.longitude?.toString() ?? '',
    );
    _isActive = record?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Customer' : 'Add Customer'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(
                  key: const ValueKey('customer-name'),
                  controller: _nameController,
                  label: 'Customer Name',
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _field(
                  key: const ValueKey('customer-address'),
                  controller: _addressController,
                  label: 'Address',
                  validator: _required,
                ),
                const SizedBox(height: 12),
                if (!widget.apiMode) ...[
                  _field(
                    key: const ValueKey('customer-city'),
                    controller: _cityController,
                    label: 'City',
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                ],
                _field(
                  key: const ValueKey('customer-phone'),
                  controller: _phoneController,
                  label: 'Phone',
                  keyboardType: TextInputType.phone,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                if (widget.apiMode) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          key: const ValueKey('customer-latitude'),
                          controller: _latitudeController,
                          label: 'Latitude',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: _validateLatitude,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field(
                          key: const ValueKey('customer-longitude'),
                          controller: _longitudeController,
                          label: 'Longitude',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          validator: _validateLongitude,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Coordinates are required by the customer API.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                    ),
                  ),
                ] else
                  _field(
                    key: const ValueKey('customer-email'),
                    controller: _emailController,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                SwitchListTile(
                  key: const ValueKey('customer-active'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active customer'),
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
          key: const ValueKey('save-customer'),
          onPressed: _save,
          child: Text(_isEditing ? 'Save Changes' : 'Add Customer'),
        ),
      ],
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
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
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.edit_outlined),
      ),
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

  String? _validateLatitude(String? value) =>
      _validateCoordinate(value, minimum: -90, maximum: 90);

  String? _validateLongitude(String? value) =>
      _validateCoordinate(value, minimum: -180, maximum: 180);

  String? _validateCoordinate(
    String? value, {
    required double minimum,
    required double maximum,
  }) {
    final coordinate = double.tryParse((value ?? '').trim());
    if (coordinate == null || coordinate < minimum || coordinate > maximum) {
      return 'Enter a value from $minimum to $maximum';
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
      CustomerRecord(
        id: record?.id ?? '',
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        phone: _phoneController.text.trim(),
        email: widget.apiMode ? '' : _emailController.text.trim(),
        isActive: _isActive,
        latitude: double.tryParse(_latitudeController.text.trim()),
        longitude: double.tryParse(_longitudeController.text.trim()),
      ),
    );
  }
}
