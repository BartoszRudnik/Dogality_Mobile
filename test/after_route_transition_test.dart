import 'package:dogality/core/presentation/utils/after_route_transition.dart';
import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('runs decorative work only after the route finishes entering', (
    tester,
  ) async {
    final animation = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 300),
    );
    var calls = 0;
    final cancel = runAfterRouteTransition(animation, () => calls++);

    animation.value = 0.5;
    expect(calls, 0);

    animation.value = 1;
    expect(calls, 1);

    cancel();
    animation.dispose();
  });

  testWidgets('does not start work after the route is removed', (tester) async {
    final animation = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 300),
    );
    var calls = 0;
    final cancel = runAfterRouteTransition(animation, () => calls++);

    cancel();
    animation.value = 1;
    expect(calls, 0);

    animation.dispose();
  });
}
