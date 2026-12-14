part of 'any.dart';

/// View access to the nearest [AnyScope] (Elm **view** reads model here).
extension AnyScopeBuildContext on BuildContext {
  /// Subscribes to model slice [S]; rebuilds when [S] changes.
  S watch<S>() => _AnyProvider.watch<S>(this);

  /// Reads [S] once without subscribing.
  S read<S>() => _AnyProvider.read<S>(this);

  /// Like [watch], but returns `null` when no [AnyScope] ancestor exists.
  S? maybeWatch<S>() => _AnyProvider.maybeWatch<S>(this);

  /// Delivers a [Msg] to the scope (Elm: same as **update** after routing).
  Future<void> dispatch(Msg msg) => _AnyProvider.dispatch(this, msg);

  /// Alias for [dispatch] — Elm-style naming.
  Future<void> send(Msg msg) => dispatch(msg);
}