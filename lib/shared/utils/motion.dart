import 'package:flutter/material.dart';

/// Reads the system/user reduced-motion preference.
/// Wrap authored animations with `if (useReducedMotion(context)) ... else ...`
/// or use `AnimationController` with `vsync` that respects this.
bool useReducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Convenience: returns a no-op curve/duration when reduced motion is on.
Curve curveOrNone(Curve curve, BuildContext context) =>
    useReducedMotion(context) ? Curves.linear : curve;

Duration durationOrZero(Duration duration, BuildContext context) =>
    useReducedMotion(context) ? Duration.zero : duration;