import 'package:any/any.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixtures.dart';

void main() {
  group('Msg.function', () {
    testWidgets('dispatches inline command bodies', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        AnyScope(
          init: (_) => [const CounterState(0)],
          child: Builder(
            builder: (buildContext) {
              context = buildContext;
              return const SizedBox();
            },
          ),
        ),
      );

      await context.dispatch(
        Msg.function(
          (f) => f.update<CounterState>(
            (s) => s.copyWith(value: s.value + 3),
          ),
        ),
      );
      await tester.pump();
      expect(context.read<CounterState>().value, 3);
    });

    testWidgets('bootstrap runs when scope starts', (tester) async {
      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          bootstrap: [
            Msg.function(
              (f) => f.update<CounterState>(
                (s) => s.copyWith(value: 7),
              ),
            ),
          ],
          child: Builder(
            builder: (context) =>
                Text('counter:${context.watch<CounterState>().value}'),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('counter:7'), findsOneWidget);
    });
  });

  group('AnyRunOnce', () {
    testWidgets('dispatches after first frame', (tester) async {
      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          child: AnyRunOnce(
            msg: Msg.function(
              (f) => f.update<CounterState>(
                (s) => s.copyWith(value: 2),
              ),
            ),
            child: Builder(
              builder: (context) =>
                  Text('counter:${context.watch<CounterState>().value}'),
            ),
          ),
        ),
      );

      expect(find.text('counter:0'), findsOneWidget);
      await tester.pump();
      expect(find.text('counter:2'), findsOneWidget);
    });
  });

  group('AnyMsgEffect', () {
    testWidgets('re-dispatches when msg changes', (tester) async {
      Msg msg = Msg.function(
        (f) => f.update<CounterState>(
          (s) => s.copyWith(value: 1),
        ),
      );

      await tester.pumpWidget(
        scopeApp(
          init: (_) => [const CounterState(0)],
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                AnyMsgEffect(
                  msg: msg,
                  child: Builder(
                    builder: (context) =>
                        Text('counter:${context.watch<CounterState>().value}'),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      msg = Msg.function(
                        (f) => f.update<CounterState>(
                          (s) => s.copyWith(value: 9),
                        ),
                      );
                    });
                  },
                  child: const Text('swap'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('counter:1'), findsOneWidget);

      await tester.tap(find.text('swap'));
      await tester.pump();
      await tester.pump();
      expect(find.text('counter:9'), findsOneWidget);
    });
  });
}