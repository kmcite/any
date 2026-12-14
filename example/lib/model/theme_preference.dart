/// Mutable theme preference slice (in-place updates via [ModelRef.update]).
class ThemePreference {
  ThemePreference({this.dark = false});

  bool dark;
}