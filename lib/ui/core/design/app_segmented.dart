import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One option of an [AppSegmented] control.
class AppSegment<T> {
  const AppSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Inset track with a panel-colored selected segment: the app's one segmented control.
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

  /// Whether every label fits side by side at the current text size.
  bool _fits(BuildContext context, double width) {
    final available =
        (width - Space.s1 / 2 * (segments.length + 1)) / segments.length -
        Space.s1 * 2;
    return segments.every((segment) {
      final painter = TextPainter(
        text: TextSpan(text: segment.label, style: context.text.labelLarge),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final text = painter.width;
      painter.dispose();
      final icon = segment.icon == null ? 0 : Sizes.iconSm + Space.s1;
      return text + icon <= available;
    });
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.bgSubtle,
      borderRadius: BorderRadius.circular(Radii.sm),
    ),
    child: Padding(
      padding: const EdgeInsets.all(Space.s1 / 2),
      child: LayoutBuilder(
        builder: (context, constraints) => _fits(context, constraints.maxWidth)
            ? Row(
                spacing: Space.s1 / 2,
                children: [
                  for (final segment in segments)
                    Expanded(child: _option(context, segment)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final segment in segments) _option(context, segment),
                ],
              ),
      ),
    ),
  );

  Widget _option(BuildContext context, AppSegment<T> segment) {
    final active = segment.value == selected;
    final color = active
        ? context.colors.textPrimary
        : context.colors.textSecondary;
    return Semantics(
      button: true,
      selected: active,
      label: segment.label,
      onTap: () => onChanged(segment.value),
      excludeSemantics: true,
      child: Material(
        color: active ? context.scheme.surfaceContainerLow : Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.sm / 2),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(segment.value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sizes.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.s1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: Space.s1,
                children: [
                  if (segment.icon case final icon?)
                    Icon(icon, size: Sizes.iconSm, color: color),
                  Flexible(
                    child: Text(
                      segment.label,
                      textAlign: TextAlign.center,
                      style: context.text.labelLarge?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
