import 'package:material_ui/material_ui.dart';

/// Shows shared content in a dialog at 600px or wider, otherwise in a sheet.
///
/// The builder receives the overlay context, which can be used to pop a result.
/// Scrollable content should manage its own scrolling inside the available height.
Future<T?> showAdaptivePopup<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 440,
  bool isDismissible = true,
  bool showDragHandle = true,
  EdgeInsets contentPadding = const EdgeInsets.all(16),
}) {
  if (MediaQuery.sizeOf(context).width >= 600) {
    return showDialog<T>(
      useRootNavigator: false,
      context: context,
      barrierDismissible: isDismissible,
      builder: (overlayContext) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: MediaQuery.sizeOf(overlayContext).height * .85,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: contentPadding,
              child: builder(overlayContext),
            ),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    showDragHandle: showDragHandle,
    clipBehavior: Clip.antiAlias,
    builder: (overlayContext) => SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          contentPadding.left,
          showDragHandle ? 0 : contentPadding.top,
          contentPadding.right,
          MediaQuery.viewInsetsOf(overlayContext).bottom +
              contentPadding.bottom,
        ),
        child: builder(overlayContext),
      ),
    ),
  );
}
