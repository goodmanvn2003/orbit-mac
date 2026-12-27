import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/theme.dart';
import '../ui/tokens.dart';

export '../ui/tokens.dart' show OrbitColors, OrbitRadii, OrbitSpacing;

/// Onboarding shares the app theme so buttons, inputs, sheets and toasts stay
/// consistent with the rest of Orbit.
ThemeData orbitOnboardingTheme() => orbitTheme(
      dark: OrbitColors.isDark,
      dynamicSeed: orbitDynamicSeed,
    );

const double _maxContentWidth = 520;

/// Padding that centers setup content in a column of at most 520 wide.
///
/// The width limit has to sit outside `SliverFillRemaining`. It measures its
/// child at the full width it is given, so a limit inside it wraps text onto
/// more lines than were measured, and the column overflows.
EdgeInsets orbitOnboardingPadding(double width) => EdgeInsets.symmetric(
      horizontal: math.max(OrbitSpacing.five, (width - _maxContentWidth) / 2),
      vertical: OrbitSpacing.five,
    );
