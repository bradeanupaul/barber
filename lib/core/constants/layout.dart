import 'package:flutter/material.dart';

/// Shared radii and spacing for a consistent premium feel.
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  static BorderRadius get cardBorderRadius =>
      const BorderRadius.all(Radius.circular(lg));

  static BorderRadius get sheetTopBorderRadius =>
      const BorderRadius.vertical(top: Radius.circular(lg));

  static BorderRadius get bottomNavBorderRadius =>
      const BorderRadius.vertical(top: Radius.circular(md));
}

abstract final class AppInsets {
  static const EdgeInsets screenHorizontal =
      EdgeInsets.symmetric(horizontal: 20);
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: 20, vertical: 16);
}
