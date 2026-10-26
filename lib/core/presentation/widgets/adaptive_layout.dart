import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Layout decisions use the current viewport, including a resized Split View.
abstract final class DogalityLayout {
  static const navigationBreakpoint = 600.0;
  static const detailsBreakpoint = 840.0;
  static const readingWidth = 720.0;
  static const cardWidth = 260.0;
  static const spacing = 16.0;

  static int columns(double width) => math.max(
    1,
    ((width + spacing) / (cardWidth + spacing)).floor(),
  );
}

/// Constrains the viewport, rather than putting a scroll view inside another.
class DogalityContent extends StatelessWidget {
  const DogalityContent({
    required this.child,
    this.maxWidth = DogalityLayout.readingWidth,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    bottom: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

/// Natural-height cards in lazy rows; no fixed aspect ratio clips large text.
class AdaptiveSliverCards extends StatelessWidget {
  const AdaptiveSliverCards({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final columns = math.min(
        DogalityLayout.columns(constraints.crossAxisExtent),
        math.max(1, itemCount),
      );
      return SliverList.builder(
        itemCount: (itemCount / columns).ceil(),
        itemBuilder: (context, row) => Padding(
          padding: const EdgeInsets.only(bottom: DogalityLayout.spacing),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) const SizedBox(width: DogalityLayout.spacing),
                Expanded(
                  child: row * columns + column < itemCount
                      ? itemBuilder(context, row * columns + column)
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class AdaptiveCardList extends StatelessWidget {
  const AdaptiveCardList({
    required this.itemCount,
    required this.itemBuilder,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverPadding(
        padding: padding,
        sliver: AdaptiveSliverCards(
          itemCount: itemCount,
          itemBuilder: itemBuilder,
        ),
      ),
    ],
  );
}
