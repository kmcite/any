import 'dart:async';

import 'package:any/any.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixtures.dart';

class TickRepository {
  TickRepository(this.ticks);

  final Stream<int> ticks;
}

void main() {
  group('subscriptions', () {
    testWidgets('commits stream values into matching state slices', (
      tester,
    ) async {
      final controller = StreamController<CounterState>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          subscriptions: (_) => [controller.stream],
          child: Builder(
            builder: (context) =>
                Text('counter:${context.watch<CounterState>().value}'),
          ),
        ),
      );

      expect(find.text('counter:0'), findsOneWidget);
      controller.add(const CounterState(3));
      await tester.pump();
      await tester.pump();
      expect(find.text('counter:3'), findsOneWidget);
    });

    testWidgets('subscriptions builder can use Init repos', (tester) async {
      final controller = StreamController<int>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        scopeApp(
          repositories: [Binding(TickRepository(controller.stream))],
          init: (_) => [const CounterState(0)],
          subscriptions: (f) => [
            f.getRepository<TickRepository>().ticks.map(
              (n) => CounterState(n),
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

    testWidgets('cancels listeners when AnyScope disposes', (tester) async {
      final controller = StreamController<CounterState>();
      addTearDown(controller.close);
      var builds = 0;

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          subscriptions: (_) => [controller.stream],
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
      controller.add(const CounterState(9));
      await tester.pump();
      await tester.pump();
      expect(builds, 1);
    });

    testWidgets('events of unregistered types are logged, not committed', (
      tester,
    ) async {
      final controller = StreamController<Object>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(5)],
          subscriptions: (_) => [controller.stream],
          child: Builder(
            builder: (context) =>
                Text('counter:${context.watch<CounterState>().value}'),
          ),
        ),
      );

      controller.add(const LabelState('nope'));
      await tester.pump();
      await tester.pump();
      expect(find.text('counter:5'), findsOneWidget);
    });

    testWidgets('stream errors are logged, not committed', (tester) async {
      final controller = StreamController<CounterState>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(5)],
          subscriptions: (_) => [controller.stream],
          child: Builder(
            builder: (context) =>
                Text('counter:${context.watch<CounterState>().value}'),
          ),
        ),
      );

      controller.addError(StateError('boom'));
      await tester.pump();
      await tester.pump();
      expect(find.text('counter:5'), findsOneWidget);
    });
  });
}
