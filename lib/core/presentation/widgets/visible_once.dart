import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Runs the callback once when at least half of the child is actually visible.
class VisibleOnce extends StatefulWidget {
  const VisibleOnce({required this.onVisible, required this.child, super.key});

  final VoidCallback onVisible;
  final Widget child;

  @override
  State<VisibleOnce> createState() => _VisibleOnceState();
}

class _VisibleOnceState extends State<VisibleOnce> {
  ScrollPosition? _scrollPosition;
  bool _seen = false;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _scrollPosition) {
      _scrollPosition?.removeListener(_schedule);
      _scrollPosition = position;
      position?.addListener(_schedule);
    }
    _schedule();
  }

  @override
  void didUpdateWidget(VisibleOnce oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  void _schedule() {
    if (_seen || _scheduled || !mounted) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted ||
          _seen ||
          !TickerMode.valuesOf(context).enabled ||
          !(ModalRoute.of(context)?.isCurrent ?? true)) {
        return;
      }
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final bounds = box.localToGlobal(Offset.zero) & box.size;
      var viewportBounds = Offset.zero & MediaQuery.sizeOf(context);
      final RenderObject? viewport = RenderAbstractViewport.maybeOf(box);
      if (viewport is RenderBox && viewport.hasSize) {
        viewportBounds = viewportBounds.intersect(
          viewport.localToGlobal(Offset.zero) & viewport.size,
        );
      }
      final visible = bounds.intersect(viewportBounds);
      if (bounds.isEmpty ||
          visible.isEmpty ||
          visible.width * visible.height < bounds.width * bounds.height * .5) {
        return;
      }
      _seen = true;
      widget.onVisible();
    });
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_schedule);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
