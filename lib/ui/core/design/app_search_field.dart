import 'package:authora/design_system/tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The one search input. It sits on a filled surface without an outline so it
/// reads as a tool above the content, not as a form to complete.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    this.fieldKey,
    this.clearKey,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.focusNode,
    this.onClear,
    this.clearTooltip,
  });

  final Key? fieldKey;
  final Key? clearKey;
  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Shows a clear button while set.
  final VoidCallback? onClear;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border([BorderSide side = BorderSide.none]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          borderSide: side,
        );
    return TextField(
      key: fieldKey,
      controller: controller,
      focusNode: focusNode,
      onTapOutside: (_) => focusNode?.unfocus(),
      textInputAction: TextInputAction.search,
      autocorrect: false,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: context.text.bodyLarge?.copyWith(
          color: context.colors.textSecondary,
        ),
        fillColor: context.colors.bgSubtle,
        border: border(),
        enabledBorder: border(),
        focusedBorder: border(
          BorderSide(color: context.scheme.primary, width: 2),
        ),
        prefixIcon: const Icon(LucideIcons.search, size: Sizes.iconMd),
        suffixIcon: onClear == null
            ? null
            : IconButton(
                key: clearKey,
                tooltip: clearTooltip,
                onPressed: onClear,
                icon: const Icon(LucideIcons.x),
              ),
      ),
    );
  }
}
