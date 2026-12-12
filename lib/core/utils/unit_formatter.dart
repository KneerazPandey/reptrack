import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';

/// Conversion constant: 1 kg = 2.20462 lbs
const double _kgToLbs = 2.2046226218;

/// All weights are stored internally in kg.
/// This extension reads the user's preference and formats for display.
extension UnitFormatting on WidgetRef {
  /// The user's preferred display unit ('kg' or 'lbs').
  String get weightUnit => read(profileProvider)?.weightUnit ?? 'kg';

  /// True if the user prefers imperial (lbs).
  bool get isImperial => weightUnit == 'lbs';

  /// Format a weight value for display. Stored value is always in kg.
  ///
  /// Example (metric user):
  ///   ref.displayWeight(60.0) → "60 kg"
  ///
  /// Example (imperial user):
  ///   ref.displayWeight(60.0) → "132.3 lbs"
  String displayWeight(
    double kgValue, {
    int decimals = 1,
    bool withUnit = true,
  }) {
    final displayed = _convertFromKg(kgValue);
    final numberStr = displayed
        .toStringAsFixed(decimals)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    return withUnit ? '$numberStr $weightUnit' : numberStr;
  }

  /// Format a weight number only (no unit suffix) — for steppers/inputs.
  String displayWeightNumber(double kgValue, {int decimals = 1}) {
    return displayWeight(kgValue, decimals: decimals, withUnit: false);
  }

  /// Format a volume value (weight × reps) for display.
  /// Stored value is always kg·reps. Converts to lbs·reps for imperial users.
  String displayVolume(double kgVolume, {bool withUnit = true}) {
    final displayed = _convertFromKg(kgVolume);
    final numberStr = displayed.toStringAsFixed(0);
    return withUnit ? '$numberStr $weightUnit' : numberStr;
  }

  /// Parse user input ("132.3") into the internal kg representation.
  ///
  /// Example (imperial user):
  ///   ref.parseWeightInput("132.3") → 60.0 (kg)
  ///
  /// Example (metric user):
  ///   ref.parseWeightInput("60") → 60.0 (kg)
  double? parseWeightInput(String input) {
    final num = double.tryParse(input.trim());
    if (num == null) return null;
    return _convertToKg(num);
  }

  /// Convert a stored kg value to the display unit (kg or lbs).
  double _convertFromKg(double kg) {
    return isImperial ? kg * _kgToLbs : kg;
  }

  /// Convert a display-unit value to kg (for storage).
  double _convertToKg(double displayValue) {
    return isImperial ? displayValue / _kgToLbs : displayValue;
  }
}
