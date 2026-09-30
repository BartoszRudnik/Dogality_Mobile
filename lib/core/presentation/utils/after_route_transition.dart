import 'package:flutter/animation.dart';

VoidCallback runAfterRouteTransition(
  Animation<double>? animation,
  VoidCallback action,
) {
  if (animation == null || animation.status == AnimationStatus.completed) {
    action();
    return () {};
  }

  var active = true;
  late AnimationStatusListener listener;
  listener = (status) {
    if (!active || status != AnimationStatus.completed) return;
    active = false;
    animation.removeStatusListener(listener);
    action();
  };
  animation.addStatusListener(listener);

  return () {
    active = false;
    animation.removeStatusListener(listener);
  };
}
