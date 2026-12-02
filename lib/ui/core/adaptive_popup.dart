import 'package:authora/ui/core/design/design_tokens.dart';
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
  EdgeInsets contentPadding = const EdgeInsets.all(16),
}) => showDialog<T>(
  useRootNavigator: false,
  context: context,
  barrierDismissible: isDismissible,
  barrierColor: Colors.black.withValues(alpha: .7),
  builder: (overlayContext) {
    final colors = Theme.of(overlayContext).colorScheme;
    final media = MediaQuery.of(overlayContext);
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg + media.viewInsets.bottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: media.size.height * .85,
            ),
            child: Material(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: contentPadding,
                child: builder(overlayContext),
              ),
            ),
          ),
        ),
      ),
    );
  },
);
