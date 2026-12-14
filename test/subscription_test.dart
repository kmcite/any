import 'dart:async';

import 'package:any/any.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixtures.dart';

class TickRepository {
  TickRepository(this.ticks);

  final Stream<int> ticks;
}

class _OnAdd extends Msg {
  const _OnAdd(this.by);
  final int by;

  @override
  void update(ModelRef f) {
    f.update<CounterState>((s) => s.copyWith(value: s.value + by));
  }
}

void main() {
  group('Subscription', () {
    testWidgets('maps stream events to dispatched commands', (tester) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          subscriptions: (_) => [
            Subscription.listen(() => controller.stream, (n) => _OnAdd(n)),
          ],
          child: Builder(
            builder: (context) =>
                Text('counter:${context.watch<CounterState>().value}'),
          ),
        ),
      );

      expect(find.text('counter:0'), findsOneWidget);
      controller.add(3);
      await tester.pump();
      await tester.pump();
      expect(find.text('counter:3'), findsOneWidget);
    });

    testWidgets('Subscription.msgs passes through command stream', (
      tester,
    ) async {
      final controller = StreamController<Msg>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(5)],
          subscriptions: (_) => [
            Subscription.msgs(() => controller.stream),
          ],
          child: Builder(
            builder: (context) =>
                Text('counter:${context.watch<CounterState>().value}'),
          ),
        ),
      );

      controller.add(const _OnAdd(2));
      await tester.pump();
      await tester.pump();
      expect(find.text('counter:7'), findsOneWidget);
    });

    testWidgets('subscriptions builder can use Init repos', (tester) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        scopeApp(
          repositories: [Binding(TickRepository(controller.stream))],
          init: (_) => [const CounterState(0)],
          subscriptions: (f) => [
            Subscription.listen(
              () => f.getRepository<TickRepository>().ticks,
              (n) => _OnAdd(n),
            ),
          ],
          child: Builder(
            builder: (context) =>
                Text('counter:${context.watch<CounterState>().value}'),
          ),
        ),
      );

      controller.add(10);
      await tester.pump();
      await tester.pump();
      expect(find.text('counter:10'), findsOneWidget);
    });

    testWidgets('stream provider runs when scope binds, not when list is built', (
      tester,
    ) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);
      var providerCalls = 0;

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          subscriptions: (_) => [
            Subscription.listen(
              () {
                providerCalls++;
                return controller.stream;
              },
              (n) => _OnAdd(n),
            ),
          ],
          child: const SizedBox(),
        ),
      );

      expect(providerCalls, 1);
    });

    testWidgets('cancels listeners when AnyScope disposes', (tester) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);
      var builds = 0;

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          subscriptions: (_) => [
            Subscription.listen(() => controller.stream, (n) => _OnAdd(n)),
          ],
          child: Builder(
            builder: (context) {
              builds++;
              return Text('counter:${context.watch<CounterState>().value}');
            },
          ),
        ),
      );
      expect(builds, 1);

      await tester.pumpWidget(const SizedBox());
      controller.add(9);
      await tester.pump();
      await tester.pump();
      expect(builds, 1);
    });
  });
}