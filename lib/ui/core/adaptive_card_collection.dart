import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

class AdaptiveCardCollection extends StatelessWidget {
  const AdaptiveCardCollection({
    super.key,
    required this.grid,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
  });
  final bool grid;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final useGrid = grid && MediaQuery.sizeOf(context).width >= 600;
      final columns = useGrid
          ? (constraints.maxWidth / (280 * math.max(1, scale))).floor().clamp(
              1,
              4,
            )
          : 1;
      // Lazy rows keep variable-height cards (tags, PIN inputs and HOTP actions)
      // intact without forcing them into a fixed-height grid tile.
      return ListView.separated(
        padding: padding,
        key: ValueKey(useGrid ? 'account-grid' : 'account-list'),
        itemCount: (itemCount / columns).ceil(),
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, row) => _EqualHeightRow(
          children: [
            for (var column = 0; column < columns; column++) ...[
              if (column > 0) const SizedBox(width: 8),
              Expanded(
                child: row * columns + column < itemCount
                    ? itemBuilder(context, row * columns + column)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _EqualHeightRow extends Row {
  const _EqualHeightRow({required super.children});

  @override
  RenderFlex createRenderObject(BuildContext context) => _EqualHeightFlex(
    textDirection: Directionality.of(context),
  );
}

class _EqualHeightFlex extends RenderFlex {
  _EqualHeightFlex({required super.textDirection});

  @override
  void performLayout() {
    super.performLayout();
    // Measure natural heights first; then stretch each card without intrinsic
    // queries, which are unsupported by the token's LayoutBuilder.
    var child = firstChild;
    while (child != null) {
      child.layout(
        BoxConstraints(
          minWidth: child.size.width,
          maxWidth: child.size.width,
          minHeight: size.height,
        ),
        parentUsesSize: true,
      );
      final data = child.parentData! as FlexParentData;
      data.offset = Offset(data.offset.dx, 0);
      child = data.nextSibling;
    }
  }
}
