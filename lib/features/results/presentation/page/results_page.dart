import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/after_route_transition.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/results/presentation/screen/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({required this.userAnswers, super.key});

  final Map<String, Object> userAnswers;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ResultsCubit>(
      create: (context) => sl<ResultsCubit>(),
      child: _MatchingEntrance(userAnswers: userAnswers),
    );
  }
}

/// Paint Dogi during route entrance before starting even a cached calculation.
/// Keep feedback readable for at least two seconds without delaying the work.
/// Reduced-motion routes start work after their first visible frame.
class _MatchingEntrance extends StatefulWidget {
  const _MatchingEntrance({required this.userAnswers});

  final Map<String, Object> userAnswers;

  @override
  State<_MatchingEntrance> createState() => _MatchingEntranceState();
}

class _MatchingEntranceState extends State<_MatchingEntrance> {
  static const _minimumLoadingDuration = Duration(seconds: 2);
  VoidCallback? _cancelEntrance;
  bool _scheduled = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback(_afterFirstVisibleFrame);
  }

  void _afterFirstVisibleFrame(Duration _) {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    // Cupertino transitions first lay out the incoming route offstage. That
    // measurement frame does not count as visible loading feedback.
    var offstage = route?.offstage == true;
    var ancestor = context.findRenderObject();
    while (ancestor != null && !offstage) {
      if (ancestor is RenderOffstage) offstage = ancestor.offstage;
      ancestor = ancestor.parent;
    }
    if (offstage) {
      WidgetsBinding.instance.addPostFrameCallback(_afterFirstVisibleFrame);
      WidgetsBinding.instance.scheduleFrame();
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _start();
    } else {
      _cancelEntrance = runAfterRouteTransition(route?.animation, _start);
    }
  }

  void _start() {
    if (!mounted || _started) return;
    _started = true;
    _cancelEntrance?.call();
    context
        .read<ResultsCubit>()
        .calculateResults(
          widget.userAnswers,
          minimumLoadingDuration: _minimumLoadingDuration,
        )
        .ignore();
  }

  @override
  void dispose() {
    _cancelEntrance?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ResultsScreen(
    userAnswers: widget.userAnswers,
    minimumLoadingDuration: _minimumLoadingDuration,
  );
}
