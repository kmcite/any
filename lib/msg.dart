part of 'any.dart';

/// Transforms the current value of model slice [S] into its next value.
typedef Updater<S> = S Function(S state);

/// Builds the initial model for [AnyScope] (Elm **init**).
typedef InitBuilder = List<Object> Function(Init f);

/// Repository lookup while running **init** (`init: (f) => …`).
abstract interface class Init {
  R getRepository<R>();
}

/// Passed to [Msg.update] — the only place that may commit model changes (Elm **update**).
abstract interface class ModelRef {
  /// Current model slice [S] (msgs do not subscribe; use [AnyScopeBuildContext.watch] in view).
  S read<S>();
  R getRepository<R>();

  /// Commits an update for [S] and notifies subscribers.
  ///
  /// Always bumps the version for [S], even when [updater] returns the same
  /// instance. That makes in-place mutation of mutable models reactive:
  /// `f.update<ThemePreference>((t) => t..dark = !t.dark)`.
  void update<S>(Updater<S> updater);
}

/// Callback shape for [Msg.function].
typedef MsgFn = FutureOr<void> Function(ModelRef f);

/// Elm **Msg** — every event that may change the model.
abstract class Msg {
  const Msg();

  /// Runs [run] without declaring a [Msg] subclass.
  ///
  /// Optional [debugLabel] appears in debug logs (`any.scope`) instead of
  /// `_FunctionMsg`.
  factory Msg.function(MsgFn run, {String? debugLabel}) = _FunctionMsg;

  /// Elm **update** body for this message.
  FutureOr<void> update(ModelRef f);

  /// Short name for scope debug logging.
  String get logLabel => runtimeType.toString();
}

final class _FunctionMsg extends Msg {
  _FunctionMsg(this._run, {this.debugLabel});

  final MsgFn _run;
  final String? debugLabel;

  @override
  FutureOr<void> update(ModelRef f) => _run(f);

  @override
  String get logLabel => debugLabel ?? 'Msg.function';
}
