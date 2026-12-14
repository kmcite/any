import 'dart:async';

import 'package:any/any.dart';
import 'package:material_ui/material_ui.dart';

/// Subscription-driven msg: rotates [ThemeMode] every few seconds.
class OnThemeTick extends Msg {
  const OnThemeTick();

  @override
  void update(ModelRef f) {
    f.update<ThemeMode>(
      (themeMode) => switch (themeMode) {
        ThemeMode.light => ThemeMode.system,
        ThemeMode.system => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.light,
      },
    );
  }
}

final autoCounter = StreamController<int>.broadcast();

Stream<OnThemeTick> themeTickStream() async* {
  yield* Stream.periodic(
    const Duration(seconds: 5),
    (_) => const OnThemeTick(),
  );
}
