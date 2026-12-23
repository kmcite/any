part of 'any.dart';

/// Builds Elm **subscriptions** for [AnyScope].
///
/// Each stream must emit values whose `runtimeType` matches a state slice
/// registered in `init`; every event commits the emitted object as that
/// slice's new value — no [Msg] involved. Derive streams from repositories
/// (`f.getRepository<R>()`); use [AnyScope.bootstrap] or `context.send` for
/// events that need command logic.
typedef SubscriptionsBuilder = List<Stream<Object>> Function(Init f);

List<Stream<Object>> _emptySubscriptions(Init f) => const [];
