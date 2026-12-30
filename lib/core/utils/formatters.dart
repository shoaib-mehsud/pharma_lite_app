import 'package:flutter/material.dart';

/// TextStyle helpers for PharmaLite POS numeric displays.
extension PharmaTabularTextStyle on TextStyle {
  /// Applies tabular (monospaced) figures so prices, stock counts,
  /// batch ratios, and barcodes align cleanly.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

/// Returns `"{count} {singular}"` when `count == 1`, or
/// `"{count} {plural ?? '${singular}s'}"` otherwise.
String pluralize(int count, String singular, [String? plural]) {
  final word = count == 1 ? singular : (plural ?? '${singular}s');
  return '$count $word';
}
