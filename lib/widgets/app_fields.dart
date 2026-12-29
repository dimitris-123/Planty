import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

InputDecoration _fieldDecoration(
  BuildContext context,
  String label,
  String? hint,
) {
  final theme = Theme.of(context);
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppTheme.gap),
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    hintStyle: theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
    border: outline,
    enabledBorder: outline.copyWith(
      borderSide: BorderSide(color: theme.colorScheme.outline),
    ),
    contentPadding:
        theme.inputDecorationTheme.contentPadding ??
        const EdgeInsets.symmetric(
          horizontal: AppTheme.inset,
          vertical: AppTheme.inset,
        ),
  );
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.initialValue,
    this.controller,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.obscureText = false,
    this.decoration,
  }) : assert(controller == null || initialValue == null);

  final String label;
  final String? hint;
  final String? initialValue;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool obscureText;
  final InputDecoration? decoration;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: initialValue,
    enabled: enabled,
    obscureText: obscureText,
    autocorrect: !obscureText,
    enableSuggestions: !obscureText,
    validator: validator,
    onChanged: onChanged,
    decoration: decoration ?? _fieldDecoration(context, label, hint),
    style: Theme.of(context).textTheme.bodyLarge,
  );
}

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.hint,
    this.validator,
  });

  final String label;
  final String? hint;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    initialValue: value,
    items: items,
    onChanged: onChanged,
    validator: validator,
    isExpanded: true,
    iconEnabledColor: Theme.of(context).inputDecorationTheme.suffixIconColor,
    style: Theme.of(context).textTheme.bodyLarge,
    decoration: _fieldDecoration(context, label, hint),
  );
}
