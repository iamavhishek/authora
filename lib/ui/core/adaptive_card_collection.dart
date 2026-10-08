import 'dart:math' as math;

import 'package:flutter/material.dart';

class AdaptiveCardCollection extends StatelessWidget {
  const AdaptiveCardCollection({
    super.key,
    required this.grid,
    required this.itemCount,
    required this.itemBuilder,
  });
  final bool grid;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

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
        key: ValueKey(useGrid ? 'account-grid' : 'account-list'),
        itemCount: (itemCount / columns).ceil(),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, row) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < columns; column++) ...[
              if (column > 0) const SizedBox(width: 12),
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
