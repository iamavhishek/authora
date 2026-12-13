import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One option of an [AppSegmented] control.
class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Inset track with a raised selected pill: the app's one segmented control.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.s1 / 2),
        child: Row(
          spacing: Space.s1 / 2,
          children: [
            for (final segment in segments)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: segment.value == selected,
                  label: segment.label,
                  excludeSemantics: true,
                  child: Material(
                    color: segment.value == selected
                        ? scheme.surface
                        : Colors.transparent,
                    elevation: segment.value == selected ? 1 : 0,
                    shadowColor: Colors.black,
                    borderRadius: BorderRadius.circular(Radii.sm / 2),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onChanged(segment.value),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: Sizes.touchMin,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.s1,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: Space.s1,
                            children: [
                              if (segment.icon != null)
                                Icon(
                                  segment.icon,
                                  size: Sizes.iconSm,
                                  color: segment.value == selected
                                      ? colors.textPrimary
                                      : colors.textSecondary,
                                ),
                              Flexible(
                                child: Text(
                                  segment.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.labelLarge?.copyWith(
                                    color: segment.value == selected
                                        ? colors.textPrimary
                                        : colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
