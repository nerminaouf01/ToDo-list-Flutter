import 'package:flutter/material.dart';

class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color accentColor;

  const AppThemeExtension({
    required this.accentColor,
  });

  @override
  AppThemeExtension copyWith({Color? accentColor}) {
    return AppThemeExtension(
      accentColor: accentColor ?? this.accentColor,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
    );
  }
}
