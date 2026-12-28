import 'dart:math' as math;

import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The navigator that sheets and dialogs open on: the outermost one inside the
/// security gate.
///
/// It covers the whole app, navigation bar included, but stays *under* the
/// lock screen, so locking hides whatever was open. The gate itself sits
/// directly on the root navigator, so its prompts open there, above the lock.
NavigatorState popupNavigatorOf(BuildContext context) {
  final root = Navigator.of(context, rootNavigator: true);
  var navigator = Navigator.of(context);
  while (navigator != root) {
    final parent = navigator.context.findAncestorStateOfType<NavigatorState>();
    if (parent == null || parent == root) break;
    navigator = parent;
  }
  return navigator;
}

/// Shows content the person asked for: a list to choose from or a short form.
///
/// Phones get a bottom sheet, because thumbs reach the bottom edge; it can be
/// dragged down to close. Larger screens get a centered card, because a sheet
/// far below the pointer would be the long way round.
///
/// Confirmations the app raises by itself use `showAppConfirmDialog` instead.
Future<T?> showAdaptivePopup<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 440,
  bool isDismissible = true,
}) => popupNavigatorOf(context).push(
  adaptivePopupRoute<T>(
    context: context,
    builder: builder,
    maxWidth: maxWidth,
    isDismissible: isDismissible,
  ),
);

/// The route behind [showAdaptivePopup], for callers with their own navigator.
Route<T> adaptivePopupRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 440,
  bool isDismissible = true,
}) {
  final surface = Theme.of(context).colorScheme.surfaceContainerLow;
  if (MediaQuery.sizeOf(context).width < Breakpoints.medium) {
    return ModalBottomSheetRoute<T>(
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      modalBarrierColor: Colors.black54,
      backgroundColor: surface,
      clipBehavior: Clip.antiAlias,
      builder: (context) {
        final media = MediaQuery.of(context);
        final view = MediaQueryData.fromView(View.of(context));
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              // Never under the status bar, even with the keyboard open.
              maxHeight: math.min(
                media.size.height * .9,
                media.size.height - media.viewInsets.bottom - view.padding.top,
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(Space.s2),
                child: builder(context),
              ),
            ),
          ),
        );
      },
    );
  }
  return DialogRoute<T>(
    context: context,
    barrierDismissible: isDismissible,
    builder: (context) => Dialog(
      backgroundColor: surface,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * .85,
        ),
        child: Padding(
          padding: const EdgeInsets.all(Space.s2),
          child: builder(context),
        ),
      ),
    ),
  );
}
