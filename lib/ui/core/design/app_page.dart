import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Frame of a list page: app bar, width-capped scrolling column and an
/// optional action pinned to the bottom, within thumb reach.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.bottomAction,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? bottomAction;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      top: false,
      bottom: bottomAction == null,
      child: AppPageWidth(child: child),
    ),
    bottomNavigationBar: bottomAction == null
        ? null
        : SafeArea(
            top: false,
            minimum: const EdgeInsets.all(Space.s2),
            child: AppPageWidth(heightFactor: 1, child: bottomAction!),
          ),
  );
}

/// Centers [child] and stops it growing past a comfortable reading width.
class AppPageWidth extends StatelessWidget {
  const AppPageWidth({
    super.key,
    required this.child,
    this.maxWidth = Sizes.pageMax,
    this.heightFactor,
  });

  final Widget child;
  final double maxWidth;
  final double? heightFactor;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: heightFactor,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// Scrolling list of sections with the one page margin and section gap.
class AppPageList extends StatelessWidget {
  const AppPageList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.fromLTRB(
      Space.s2,
      Space.s1,
      Space.s2,
      Space.s4,
    ),
    itemCount: children.length,
    separatorBuilder: (_, _) => const SizedBox(height: Space.s3),
    itemBuilder: (_, index) => children[index],
  );
}
