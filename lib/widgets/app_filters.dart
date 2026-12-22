import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.onSubmitted,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SearchBar(
      hintText: hint,
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppTheme.inset),
        child: SizedBox.square(
          dimension: 48,
          child: Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 4),
      ),
      backgroundColor: WidgetStatePropertyAll(
        theme.colorScheme.surfaceContainer,
      ),
      elevation: const WidgetStatePropertyAll(0),
      textStyle: WidgetStatePropertyAll(theme.textTheme.bodyLarge),
      hintStyle: WidgetStatePropertyAll(
        theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: true,
      checkmarkColor: colors.onSecondaryContainer,
      backgroundColor: Colors.white,
      selectedColor: colors.secondaryContainer,
      side: selected
          ? BorderSide.none
          : BorderSide(color: colors.outlineVariant),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: onSelected == null
            ? theme.disabledColor
            : selected
            ? colors.onSecondaryContainer
            : colors.onSurfaceVariant,
      ),
    );
  }
}
