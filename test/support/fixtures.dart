import 'dart:async';

import 'package:any/any.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class CounterRepository {
  const CounterRepository([this.initialCount = 0]);

  final int initialCount;
}

class CounterState {
  const CounterState([this.value = 0]);

  final int value;

  CounterState copyWith({int? value}) => CounterState(value ?? this.value);
}

class LabelState {
  const LabelState([this.value = 'initial']);

  final String value;
}

class MutableFlag {
  MutableFlag([this.isDark = false]);

  bool isDark;
}

class BuildCounts {
  int counter = 0;
  int label = 0;
}

class IncrementCounter extends Msg {
  const IncrementCounter([this.by = 1]);

  final int by;

  @override
  void update(ModelRef f) {
    f.update<CounterState>(
      (state) => state.copyWith(value: state.value + by),
    );
  }
}

class KeepCounter extends Msg {
  const KeepCounter();

  @override
  void update(ModelRef f) {
    final state = f.read<CounterState>();
    f.update<CounterState>((_) => state);
  }
}

class ChangeLabel extends Msg {
  const ChangeLabel([this.value = 'changed']);

  final String value;

  @override
  void update(ModelRef f) {
    f.update<LabelState>((_) => LabelState(value));
  }
}

class ChangeBoth extends Msg {
  const ChangeBoth();

  @override
  Future<void> update(ModelRef f) async {
    await Future<void>.value();
    f.update<CounterState>(
      (state) => state.copyWith(value: state.value + 1),
    );
    f.update<LabelState>((_) => const LabelState('changed'));
  }
}

class ToggleMutableFlag extends Msg {
  const ToggleMutableFlag();

  @override
  void update(ModelRef f) {
    f.update<MutableFlag>((flag) => flag..isDark = !flag.isDark);
  }
}

class AsyncIncrementCounter extends Msg {
  const AsyncIncrementCounter();

  @override
  Future<void> update(ModelRef f) async {
    await Future<void>.value();
    f.update<CounterState>(
      (state) => state.copyWith(value: state.value + 1),
    );
  }
}

class ThrowMsg extends Msg {
  const ThrowMsg();

  @override
  void update(ModelRef f) => throw ArgumentError('msg failed');
}

class ReadMissingState extends Msg {
  const ReadMissingState();

  @override
  void update(ModelRef f) {
    f.read<double>();
  }
}

class ReadMissingRepository extends Msg {
  const ReadMissingRepository();

  @override
  void update(ModelRef f) {
    f.getRepository<CounterRepository>();
  }
}

class AddRepositoryValue extends Msg {
  const AddRepositoryValue();

  @override
  void update(ModelRef f) {
    final first = f.getRepository<CounterRepository>();
    final second = f.getRepository<CounterRepository>();
    f.update<CounterState>(
      (state) => CounterState(
        state.value + first.initialCount + (identical(first, second) ? 0 : 1),
      ),
    );
  }
}

class UpdateUnregisteredState extends Msg {
  const UpdateUnregisteredState();

  @override
  void update(ModelRef f) {
    f.update<double>((value) => value + 1);
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

List<Stream<Object>> _noSubscriptions(Init f) => const [];

Widget scopeApp({
  required InitBuilder init,
  List<RepositoryBinding> repositories = const [],
  List<Msg> bootstrap = const [],
  SubscriptionsBuilder subscriptions = _noSubscriptions,
  required Widget child,
}) {
  return AnyScope(
    repositories: repositories,
    init: init,
    bootstrap: bootstrap,
    subscriptions: subscriptions,
    child: MaterialApp(home: Scaffold(body: child)),
  );
}