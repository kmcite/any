import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Drives [ThemeMode] state: cycles light → system → dark every 5 seconds.
class ThemeRepository {
  Stream<ThemeMode> get modeTicks => _modeTicks();

  static Stream<ThemeMode> _modeTicks() async* {
    const modes = [ThemeMode.light, ThemeMode.system, ThemeMode.dark];
    var index = 0;
    while (true) {
      await Future<void>.delayed(const Duration(seconds: 5));
      yield modes[index++ % modes.length];
    }
  }
}
