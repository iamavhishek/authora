import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shows content in the app's one popup style: a rounded card floating at the
/// bottom of the screen (centred and 440 px wide on large screens), with no
/// drag handle, matching the Add account menu.
///
/// The builder receives the overlay context, which can be used to pop a result.
/// Scrollable content should manage its own scrolling inside the available height.
/// [showDragHandle] is kept for call-site compatibility and is ignored.
Future<T?> showAdaptivePopup<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 440,
  bool isDismissible = true,
  bool showDragHandle = false,
  EdgeInsets contentPadding = const EdgeInsets.all(Space.s2),
}) => showDialog<T>(
  context: context,
  barrierDismissible: isDismissible,
  barrierColor: Colors.black.withValues(alpha: .7),
  builder: (overlayContext) {
    final colors = Theme.of(overlayContext).colorScheme;
    final media = MediaQuery.of(overlayContext);
    final compact = media.size.width < Breakpoints.medium;
    final handle = Padding(
      padding: const EdgeInsets.only(top: Space.s1),
      child: Center(
        child: SizedBox(
          width: Space.s4,
          height: Space.s1 / 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.outline.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(Radii.full),
            ),
          ),
        ),
      ),
    );
    final content = Padding(
      padding: contentPadding,
      child: builder(overlayContext),
    );
    if (compact) {
      // Phones: a sheet attached to the bottom edge, top corners 24.
      return Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: media.size.height * .9),
            child: Material(
              color: colors.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(Radii.lg),
              ),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    handle,
                    Flexible(child: content),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Space.s2,
            Space.s2,
            Space.s2,
            Space.s2 + media.viewInsets.bottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: media.size.height * .85,
            ),
            child: Material(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(Radii.lg),
              clipBehavior: Clip.antiAlias,
              child: content,
            ),
          ),
        ),
      ),
    );
  },
);
