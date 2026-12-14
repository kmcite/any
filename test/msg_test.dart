import 'package:any/any.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixtures.dart';

void main() {
  group('Msg / ModelRef', () {
    testWidgets('sync command reads state and repositories then commits', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        AnyScope(
          repositories: [Binding(const CounterRepository(4))],
          init: (f) => [
            CounterState(
              f.getRepository<CounterRepository>().initialCount,
            ),
          ],
          child: Builder(
            builder: (buildContext) {
              context = buildContext;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(context.watch<CounterState>().value, 4);

      await context.dispatch(const AddRepositoryValue());
      await tester.pump();

      expect(context.watch<CounterState>().value, 8);
    });

    testWidgets('async commands complete before callers continue', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        AnyScope(
          init: (_) => [const CounterState(0)],
          child: Builder(
            builder: (buildContext) {
              context = buildContext;
              return Text(
                'counter:${context.watch<CounterState>().value}',
                textDirection: TextDirection.ltr,
              );
            },
          ),
        ),
      );

      expect(find.text('counter:0'), findsOneWidget);

      final future = context.dispatch(const AsyncIncrementCounter());
      expect(find.text('counter:0'), findsOneWidget);

      await future;
      await tester.pumpAndSettle();
      expect(find.text('counter:1'), findsOneWidget);
    });

    testWidgets('command errors are rethrown and leave state unchanged', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        AnyScope(
          init: (_) => [const CounterState(0), const LabelState('safe')],
          child: Builder(
            builder: (buildContext) {
              context = buildContext;
              return const SizedBox();
            },
          ),
        ),
      );

      await expectLater(
        context.dispatch(const ThrowMsg()),
        throwsA(isA<ArgumentError>()),
      );
      await tester.pump();
      expect(context.watch<CounterState>().value, 0);
      expect(context.watch<LabelState>().value, 'safe');
    });

    testWidgets('missing state and repository lookups throw StateError', (
      tester,
    ) async {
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

      await expectLater(
        context.dispatch(const ReadMissingState()),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        context.dispatch(const ReadMissingRepository()),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        context.dispatch(const UpdateUnregisteredState()),
        throwsA(isA<StateError>()),
      );
    });

    testWidgets('Ref.update works via the update tear-off syntax', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        AnyScope(
          init: (_) => [const CounterState(1)],
          child: Builder(
            builder: (buildContext) {
              context = buildContext;
              return Text(
                'counter:${context.watch<CounterState>().value}',
                textDirection: TextDirection.ltr,
              );
            },
          ),
        ),
      );

      await context.dispatch(const _CallTearOffIncrement());
      await tester.pumpAndSettle();
      expect(find.text('counter:2'), findsOneWidget);
    });

  });
}

class _CallTearOffIncrement extends Msg {
  const _CallTearOffIncrement();

  @override
  void update(ModelRef f) {
    f.update<CounterState>(
      (state) => state.copyWith(value: state.value + 1),
    );
  }
}
