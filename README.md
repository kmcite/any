# any

Elm-shaped state for Flutter: **init** model in [AnyScope], change it only in
**[Msg.update]**, render with **`watch`**, wire outside streams with
**[Subscription]**.

| | |
|---|---|
| **Docs** | [Usage guide](doc/USAGE.md) · [Changelog](CHANGELOG.md) · [Ideas](IDEAS.md) |
| **Demo** | [`example/`](example/) — `app/`, `model/`, `msg/`, `view/` |
| **Import** | `package:any/any.dart` |

## Elm in five pieces

| Elm | any |
|-----|-----|
| **Model** | `init: (f) => […]` — one object per `runtimeType` in scope |
| **Msg** | `class OnX extends Msg { void update(ModelRef f) … }` |
| **update** | Only inside **`Msg.update`** via **`f.update<S>`** |
| **view** | Widgets — `context.watch` / `AnySelector` |
| **subscriptions** | `subscriptions: (f) => [Subscription.listen(…)]` |

## Installation

```yaml
dependencies:
  any:
    git:
      url: https://github.com/kmcite/any.git
```

```sh
flutter pub get
```

## Quick start

```dart
import 'package:any/any.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    AnyScope(
      init: (f) => [
        CounterModel(count: f.getRepository<CounterRepo>().initialCount),
      ],
      repositories: [Binding(CounterRepo())],
      child: const MaterialApp(home: CounterPage()),
    ),
  );
}

class OnIncrement extends Msg {
  const OnIncrement();

  @override
  void update(ModelRef f) {
    final current = f.read<CounterModel>().count;
    final next = f.getRepository<CounterRepo>().nextCount(current);
    f.update<CounterModel>((m) => m.copyWith(count: next));
  }
}

class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;
    return Scaffold(
      body: Center(child: Text('$count')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.send(const OnIncrement()),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

Project layout: [Usage guide](doc/USAGE.md) and the **example/** tree.

## API at a glance

| Intent | **view** (`BuildContext`) | **update** (`ModelRef f`) | **init** (`Init f`) |
|--------|---------------------------|---------------------------|---------------------|
| Watch model | `context.watch<S>()` | — | — |
| Read once | `context.read<S>()` | `f.read<S>()` | — |
| Repository | — | `f.getRepository<R>()` | `f.getRepository<R>()` |
| Commit change | — | `f.update<S>(fn)` | — |
| Send **Msg** | `context.send(msg)` / `dispatch` | — | — |

**Msg without a subclass:**

```dart
context.send(
  Msg.function(
    (f) => f.update<Draft>((d) => d.copyWith(saved: true)),
    debugLabel: 'saveDraft',
  ),
);
```

**Lifecycle:**

| API | When |
|-----|------|
| `AnyScope(bootstrap: […])` | One-shot msgs at scope creation |
| `AnyScope.subscriptions: (f) => […]` | Streams → **Msg** for scope lifetime |
| `AnyRunOnce(msg: …)` | Once after first frame |
| `AnyMsgEffect(msg: …)` | On mount and when **Msg** instance changes |

## `AnyScope`

```dart
AnyScope(
  init: (f) => [SessionModel(), CounterModel()],
  repositories: [Binding(ApiClient()), Binding.lazy(() => Db.open())],
  bootstrap: [const OnRestoreSession()],
  subscriptions: (f) => [
    Subscription.listen(
      () => f.getRepository<ApiClient>().events,
      (e) => OnApiEvent(e),
      debugLabel: 'api',
    ),
  ],
  child: const App(),
);
```

## Library layout

| File | Role |
|------|------|
| `lib/msg.dart` | `Msg`, `ModelRef`, `Init`, `InitBuilder`, `MsgFn` |
| `lib/subscription.dart` | `Subscription`, `StreamProvider` |
| `lib/any_scope.dart` | `AnyScope` |
| `lib/context.dart` | `watch` / `send` / `dispatch` |
| `lib/effect.dart` | `AnyRunOnce`, `AnyMsgEffect` |

## Public API

`AnyScope`, `Init`, `InitBuilder`, `ModelRef`, `Msg`, `Msg.function`, `MsgFn`,
`Subscription`, `SubscriptionsBuilder`, `StreamProvider`, `Updater`,
`AnyRunOnce`, `AnyMsgEffect`, `AnySelector`, `AnyScopeBuildContext`, `Binding`,
`RepositoryBinding`.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) — **Unreleased** renames `Command` → **`Msg`**, `states` → **`init`**, etc.