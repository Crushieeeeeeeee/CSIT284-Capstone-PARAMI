import 'package:flutter/material.dart';

/// Holds the current theme mode. Starts by following the device setting.
final ValueNotifier<ThemeMode> themeController =
    ValueNotifier<ThemeMode>(ThemeMode.system);

/// Flips between light and dark based on what is currently showing.
void toggleTheme(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  themeController.value = isDark ? ThemeMode.light : ThemeMode.dark;
}