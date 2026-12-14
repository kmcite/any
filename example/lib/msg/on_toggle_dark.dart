import 'package:any/any.dart';
import 'package:example/model/theme_preference.dart';

class OnToggleDark extends Msg {
  const OnToggleDark();

  @override
  void update(ModelRef f) {
    f.update<ThemePreference>(
      (theme) => theme..dark = !theme.dark,
    );
  }
}