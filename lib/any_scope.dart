part of 'any.dart';

/// Root widget that holds application state and repositories.
class AnyScope extends StatefulWidget {
  const AnyScope({
    super.key,
    required this.init,
    required this.child,
    this.repositories = const [],
    this.bootstrap = const [],
    this.subscriptions = _emptySubscriptions,
  });

  /// Elm **init** — initial model objects (one per `runtimeType`).
  final InitBuilder init;
  final List<RepositoryBinding> repositories;
  /// One-shot msgs at scope creation (before subscriptions attach).
  final List<Msg> bootstrap;
  final SubscriptionsBuilder subscriptions;
  final Widget child;

  @override
  State<AnyScope> createState() => _AnyScopeState();
}

class _AnyScopeState extends State<AnyScope> {
  late final _Scope _scope;
  final List<StreamSubscription<dynamic>> _streamSubscriptions = [];

  @override
  void initState() {
    super.initState();
    _scope = _Scope(
      init: widget.init,
      repositories: widget.repositories,
    );
    for (final msg in widget.bootstrap) {
      unawaited(
        _scope.dispatch(msg, channel: _DispatchChannel.bootstrap),
      );
    }
    final initRef = _Init(_scope);
    final streams = widget.subscriptions(initRef);
    if (streams.isNotEmpty) {
      _log('Subscriptions (${streams.length})');
    }
    for (final stream in streams) {
      _streamSubscriptions.add(
        stream.listen(
          (state) {
            try {
              _scope.updateState(state);
              _log(
                '[subscription] ${state.runtimeType} '
                '(v: ${_scope._version})',
              );
            } catch (error, stackTrace) {
              _log(
                'subscription update failed: ${state.runtimeType}',
                error: error,
                stackTrace: stackTrace,
              );
            }
          },
          onError: (Object error, StackTrace stackTrace) => _log(
            'subscription stream error',
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final subscription in _streamSubscriptions) {
      unawaited(subscription.cancel());
    }
    _scope.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AnyScopeHost(
      scope: _scope,
      child: widget.child,
    );
  }
}

/// Rebuilds only the [InheritedModel] host when [scope] notifies, not [AnyScope].
class _AnyScopeHost extends StatefulWidget {
  const _AnyScopeHost({
    required this.scope,
    required this.child,
  });

  final _Scope scope;
  final Widget child;

  @override
  State<_AnyScopeHost> createState() => _AnyScopeHostState();
}

class _AnyScopeHostState extends State<_AnyScopeHost> {
  @override
  void initState() {
    super.initState();
    widget.scope.addListener(_onScopeChanged);
  }

  @override
  void didUpdateWidget(covariant _AnyScopeHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.scope, widget.scope)) {
      oldWidget.scope.removeListener(_onScopeChanged);
      widget.scope.addListener(_onScopeChanged);
    }
  }

  @override
  void dispose() {
    widget.scope.removeListener(_onScopeChanged);
    super.dispose();
  }

  void _onScopeChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return _AnyProvider(
      scope: widget.scope,
      snapshot: widget.scope.snapshot,
      child: widget.child,
    );
  }
}

class _AnyProvider extends InheritedModel<Object> {
  const _AnyProvider({
    required this.scope,
    required this.snapshot,
    required super.child,
  });

  final _Scope scope;
  final _ScopeSnapshot snapshot;

  static S watch<S>(BuildContext context) {
    final provider = InheritedModel.inheritFrom<_AnyProvider>(
      context,
      aspect: _StateAspect<S>(),
    );
    if (provider == null) {
      throw FlutterError('No AnyScope found above this BuildContext.');
    }
    return provider.snapshot.read<S>();
  }

  static S? maybeWatch<S>(BuildContext context) {
    final provider = InheritedModel.inheritFrom<_AnyProvider>(
      context,
      aspect: _StateAspect<S>(),
    );
    return provider?.snapshot.read<S>();
  }

  static S read<S>(BuildContext context) {
    final provider = context.getInheritedWidgetOfExactType<_AnyProvider>();
    if (provider == null) {
      throw FlutterError('No AnyScope found above this BuildContext.');
    }
    return provider.snapshot.read<S>();
  }

  static Future<void> dispatch(BuildContext context, Msg msg) =>
      _provider(context).scope.dispatch(msg);

  static _AnyProvider _provider(BuildContext context) {
    final provider = context.getInheritedWidgetOfExactType<_AnyProvider>();
    if (provider == null) {
      throw FlutterError('No AnyScope found above this BuildContext.');
    }
    return provider;
  }

  @override
  bool updateShouldNotify(covariant _AnyProvider oldWidget) =>
      snapshot.version != oldWidget.snapshot.version;

  @override
  bool updateShouldNotifyDependent(
    covariant _AnyProvider oldWidget,
    Set<Object> dependencies,
  ) => dependencies.whereType<_StateDependency>().any(
    (dependency) => dependency.changed(oldWidget.snapshot, snapshot),
  );
}

abstract class _StateDependency {
  bool changed(_ScopeSnapshot oldSnapshot, _ScopeSnapshot newSnapshot);
}

class _StateAspect<S> implements _StateDependency {
  const _StateAspect();

  @override
  bool changed(_ScopeSnapshot oldSnapshot, _ScopeSnapshot newSnapshot) =>
      oldSnapshot.stateVersion<S>() != newSnapshot.stateVersion<S>();

  @override
  bool operator ==(Object other) => other is _StateAspect<S>;

  @override
  int get hashCode => S.hashCode;
}
