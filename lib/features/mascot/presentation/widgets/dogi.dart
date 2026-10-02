import 'dart:math' as math;

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:flutter/material.dart';

/// Silent, decorative mascot. All meaningful messages live in ordinary text.
/// No timers, image fetches or animation completion can block a product action.
class Dogi extends StatefulWidget {
  const Dogi({
    required this.mood,
    required this.screen,
    required this.contextName,
    this.size = 96,
    super.key,
  });

  final DogiMood mood;
  final String screen;
  final String contextName;
  final double size;

  @override
  State<Dogi> createState() => _DogiState();
}

class _DogiState extends State<Dogi> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _reduceMotion = false;
  final Set<String> _seen = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _configureMotion();
    _recordImpression();
  }

  @override
  void didUpdateWidget(Dogi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) _configureMotion();
    _recordImpression();
  }

  AnalyticsService? get _analytics =>
      sl.isRegistered<AnalyticsService>() ? sl<AnalyticsService>() : null;

  void _recordImpression() {
    final identity =
        '${widget.screen}:${widget.contextName}:${widget.mood.name}';
    if (!_seen.add(identity)) return;
    _analytics
        ?.logMascotImpression(
          screen: widget.screen,
          state: widget.mood.name,
          contextName: widget.contextName,
        )
        .ignore();
  }

  void _configureMotion() {
    _motion
      ..stop()
      ..value = 0;
    if (_reduceMotion || widget.mood == DogiMood.sleeping) return;
    if (widget.mood == DogiMood.searching || widget.mood == DogiMood.thinking) {
      _motion.repeat(reverse: true);
    } else {
      _motion.forward();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final decodeWidth = (widget.size * MediaQuery.devicePixelRatioOf(context))
        .ceil()
        .clamp(32, 1024);
    return ExcludeSemantics(
      child: GestureDetector(
        onTap: () {
          if (!_reduceMotion &&
              widget.mood != DogiMood.searching &&
              widget.mood != DogiMood.thinking) {
            _motion.forward(from: 0);
          }
          _analytics
              ?.logMascotInteraction(
                screen: widget.screen,
                interactionType: 'tap',
              )
              .ignore();
        },
        child: RepaintBoundary(
          child: SizedBox.square(
            dimension: widget.size,
            child: AnimatedBuilder(
              animation: _motion,
              child: Image.asset(
                widget.mood.assetPath,
                fit: BoxFit.contain,
                cacheWidth: decodeWidth,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const Icon(Icons.pets_outlined),
              ),
              builder: (context, child) {
                final wave = _reduceMotion
                    ? 0.0
                    : math.sin(_motion.value * math.pi);
                final celebrating =
                    widget.mood == DogiMood.celebrate ||
                    widget.mood == DogiMood.matchFound;
                return Transform.translate(
                  offset: Offset(0, -wave * (celebrating ? 8 : 3)),
                  child: Transform.rotate(
                    angle: widget.mood == DogiMood.curious ? wave * 0.045 : 0,
                    child: Transform.scale(
                      scale: 1 + wave * (celebrating ? 0.025 : 0.012),
                      child: child,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
