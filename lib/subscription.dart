part of 'any.dart';

/// Lazy stream source; evaluated when the scope attaches the listener.
typedef StreamProvider<T> = Stream<T> Function();

/// Builds Elm **subscriptions** for [AnyScope].
typedef SubscriptionsBuilder = List<Subscription> Function(Init f);

List<Subscription> _emptySubscriptions(Init f) => const [];

/// Listens to a [Stream] and dispatches a [Msg] per event on the scope.
///
/// Use [Subscription.listen] to map events to msgs, or [Subscription.msgs]
/// when the stream already emits [Msg]s.
final class Subscription {
  Subscription._(
    this._attach, {
    required this.debugLabel,
  });

  final StreamSubscription<dynamic> Function(
    Future<void> Function(Msg) dispatch,
  ) _attach;

  /// Shown in debug logs (`any.scope`) and in per-dispatch `[subscription:…]` tags.
  final String debugLabel;

  /// Each stream event becomes a [Msg] via [toMsg].
  ///
  /// Pass a [StreamProvider] so the stream is created when the scope binds,
  /// e.g. `() => f.getRepository<WsClient>().frames`.
  static Subscription listen<T>(
    StreamProvider<T> stream,
    Msg Function(T event) toMsg, {
    String? debugLabel,
  }) {
    return Subscription._(
      (dispatch) => stream().listen(
        (event) => unawaited(dispatch(toMsg(event))),
      ),
      debugLabel: debugLabel ?? 'listen',
    );
  }

  /// [stream] already emits [Msg]s (lazy [StreamProvider]).
  static Subscription msgs(
    StreamProvider<Msg> stream, {
    String? debugLabel,
  }) {
    return Subscription._(
      (dispatch) => stream().listen(
        (msg) => unawaited(dispatch(msg)),
      ),
      debugLabel: debugLabel ?? 'msgs',
    );
  }

  StreamSubscription<dynamic> bind(Future<void> Function(Msg) dispatch) =>
      _attach(dispatch);
}