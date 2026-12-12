import 'package:flutter/animation.dart';

/// How far a step running from [begin] to [end] of an entrance animation
/// has got at [t] (0–1), eased; 0 before it starts and 1 once it is done.
/// Lets one animation drive several staggered pieces of a card.
double motionStep(double t, double begin, double end, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));
