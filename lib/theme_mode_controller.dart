import 'package:flutter/material.dart';

/// Holds the app-wide appearance choice for the current app session.
class ThemeModeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  // Returns the currently selected app appearance mode.
  ThemeMode get mode => _mode;

  // Cycles through system, light, and dark appearance modes.
  void cycleMode() {
    _mode = switch (_mode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    notifyListeners();
  }
}

/// Makes the theme controller available to any screen below MaterialApp.
class ThemeModeScope extends InheritedNotifier<ThemeModeController> {
  const ThemeModeScope({
    super.key,
    required ThemeModeController controller,
    required super.child,
  }) : super(notifier: controller);

  // Finds the shared controller from a widget's build context.
  static ThemeModeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeModeScope>();
    assert(scope != null, 'ThemeModeScope is not available in this context.');
    return scope!.notifier!;
  }
}
