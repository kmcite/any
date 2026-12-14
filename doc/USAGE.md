# Usage guide

How to structure apps with **any**, choose the right read/dispatch APIs, and run
the example.

**See also:** [README](../README.md) · [CHANGELOG](../CHANGELOG.md) ·
[IDEAS](../IDEAS.md) · [Example README](../example/README.md)

## Repository layout

| Path | Purpose |
|------|---------|
| `lib/any.dart` | Stable import (`package:any/any.dart`) |
| `lib/*.dart` | Implementation `part` files |
| `example/` | Runnable demo (`path: ../`) |
| `test/*_test.dart` | One test file per library part |
| `test/support/` | Shared fixtures |

## Architecture: Elm mapping

| Elm | any | Who runs it |
|-----|-----|-------------|
| **Model** | Objects in `AnyScope.init` | Registered once; read via `f.read` / `context.watch` |
| **Msg** | **`Msg`** (+ fields = payload) | Created at call sites |
| **update** | **`void update(ModelRef f)`** only; commits via **`f.update<S>`** | `_Scope.dispatch` → never widgets |
| **view** | `StatelessWidget` (etc.) + **`context.watch`** / **`read`** | Flutter build; no `f.update` |
| **subscriptions** | **`Subscription.listen` / `.msgs`** on `AnyScope` | Scope `initState` → `dispatch` |

```
                    ┌─────────────────────────────────────┐
                    │            AnyScope                  │
                    │  states (model)  repositories      │
                    └─────────────────────────────────────┘
                                      │
        ┌─────────────────────────────┼─────────────────────────────┐
        │                             │                             │
        ▼                             ▼                             ▼
   subscriptions                  dispatch                     view (UI)
   (streams, timers,              (Msg)                    watch / read
    platform, …)                      │
        │                             ▼
        │                      Msg.update(ModelRef f)
        │                             │
        └─────────── dispatch ────────┤
                                      ▼
                               f.update<S>(…)  ← only update path
                                      │
                                      ▼
                               watch<S>() rebuilds
```

**Invariants**

1. **State changes only inside `Msg.update`** through **`f.update`**.
2. **UI never mutates scope state** — it **`dispatch`**es commands (or pure layout from `watch`).
3. **Subscriptions never call `f.update`** — they **`dispatch`** a command that encapsulates the update.
4. **`Init`** (`init: (f) =>`) seeds the model; it does not subscribe or update.

## Sources of truth vs drivers (your model)

Three roles — keep them separate:

| Role | What it is | In **any** |
|------|------------|------------|
| **Source of truth** | What the app *is right now* for UI and logic | **State objects** in `AnyScope.init` (one per `runtimeType`) |
| **Capabilities** | How you talk to the outside world | **`Binding` / `Binding.lazy`** → repositories (`f.getRepository<R>()`) |
| **Drivers of change** | What *pushes* the truth forward over time | **Streams** (and user input) → **`dispatch(Msg)`** → **`f.update`** |

```
  ┌─────────────── Binding ───────────────┐
  │  Repository (I/O, sockets, DB, streams) │
  └──────────────────┬─────────────────────┘
                     │
         Init f ──┼──► init: (f) => [State objects]  ← SOURCE OF TRUTH (t=0)
                     │         read from repos to seed
                     │
         Stream<T> ──┼──► listen ──► dispatch(On…) ──► ModelRef f.update  ← DRIVERS (t>0)
                     │                                    │
                     │                                    ▼
         UI watch ───┘                            same State objects
```

**Bootstrap (init):** `init: (f) => …` uses **`Init`** only — `f.getRepository<R>()` to
read persisted config, session snapshot, or counters, then **return initial state instances**.
Repositories help **construct** the first model; they are not the model.

**Runtime:** Repositories **expose streams** (or APIs) that **drive** updates: each event becomes
a **`Msg`**, and only **`f.update`** mutates the state objects already in scope. After an
update, those objects (or replacements via `copyWith`) remain the **only** source of truth —
the stream is history, not state.

**UI:** `context.watch<S>()` reads the truth; it does not listen to repository streams directly.
View stays a function of **scope state**, not of raw I/O.

**Repositories are not truth** (unless you deliberately store all UI data only in a repo and
mirror it into state via commands — state would still be the reactive truth for widgets).

**Bindings** wire repositories into the scope lifetime: eager `Binding(repo)` or
`Binding.lazy(() => …)` so both **`init: (f)`** and **`Msg.update(ModelRef f)`** resolve the same
instances via `getRepository`.

## Mental model (files & widgets)

```
AnyScope
├── repositories: Binding / Binding.lazy
├── init: (Init f) => [Object, …]     # one instance per runtimeType
├── bootstrap: [Msg, …]              # optional; runs at scope creation
└── child
      ├─ watch UI:     context.watch<S>() | AnySelector
      ├─ handlers:     context.read<S>() + context.dispatch(Msg)
      ├─ subscriptions: listeners → dispatch (see below)
      └─ lifecycle:    AnyRunOnce | AnyMsgEffect
```

**Flow**

1. Register **state** and **repositories** in `AnyScope`.
2. Implement **`Msg`** (or `Msg.function`) for every way the model may change.
3. **Widgets** use `context.watch` or `AnySelector` to stay in sync.
4. **Dispatch** with `await context.dispatch(…)`.

## The `f` convention

| Place | Type of `f` | What `f` can do |
|-------|-------------|-----------------|
| `init: (f) => […]` | `Init` | `f.getRepository<R>()` only |
| `void update(ModelRef f)` | `ModelRef` | `read`, `getRepository`, `update` |
| `Msg.function((f) { … })` | `ModelRef` | same as `update` |

Do not use `BuildContext` inside commands; do not read or update scope state
from the `states` builder — only repositories.

## Ref vs BuildContext

| Intent | `Ref f` (commands) | `BuildContext` (widgets) |
|--------|-------------------|--------------------------|
| Reactive read | `f.read<S>()` (no subscription) | `context.watch<S>()` |
| One-off read | `f.read<S>()` | `context.read<S>()` |
| Optional scope | — | `context.maybeWatch<S>()` → `null` |
| Repository | `f.getRepository<R>()` | — (dispatch a `Msg`) |
| Commit state | `f.update<S>(updater)` | — |
| Run command | — | `context.dispatch(Msg)` |

### Example command

```dart
class AddItem extends Msg {
  const AddItem(this.item);
  final String item;

  @override
  Future<void> call(Ref f) async {
    await f.getRepository<ItemRepository>().save(item);
    f.update<ItemListState>(
      (s) => s.copyWith(items: [...s.items, item]),
    );
  }
}
```

### Ad-hoc commands

```dart
onPressed: () => context.dispatch(
  Msg.function(
    (f) => f.update<ItemListState>(
      (s) => s.copyWith(items: [...s.items, 'draft']),
    ),
    debugLabel: 'addDraft',
  ),
),
```

Prefer **class-based** commands for reuse, tests, and `const` dispatch sites.

## Mutable vs copy-on-write

`f.update<S>` **always** bumps the version for `S`, even if the updater returns the
same instance:

```dart
class ToggleDarkCommand extends Msg {
  const ToggleDarkCommand();

  @override
  void update(ModelRef f) {
    f.update<ThemePreference>((t) => t..dark = !t.dark);
  }
}
```

Use in-place updates for small mutable models; prefer **copy-on-write** for large
or shared state.

## Choosing widget read APIs

| API | Subscribes? | When |
|-----|-------------|------|
| `context.watch<S>()` | Yes | Build methods that must track `S` |
| `context.read<S>()` | No | `onPressed`, `onChanged`, one-off reads |
| `context.maybeWatch<S>()` | Yes if in scope | `null` outside `AnyScope` |
| `AnySelector<S, R>` | Yes to `S` | Rebuild when `selector(state)` changes (`==`) |

**Rule of thumb:** build with **`watch`**; handlers with **`read`** + **`dispatch`**.

## Repositories and initial state

```dart
AnyScope(
  repositories: [
    Binding(ApiClient(baseUrl: 'https://api.example')),
    Binding.lazy(() => Database.open()),
  ],
  init: (f) => [
    SessionState(token: f.getRepository<ApiClient>().anonymousToken),
  ],
  child: const App(),
);
```

Duplicate **state** or **repository** types → `ArgumentError` at startup.

## Subscriptions

Elm **`subscriptions`** → a list of streams that produce **messages**. In **any**:

```dart
subscriptions: (f) => [
  Subscription.listen(
    () => f.getRepository<TimerRepo>().ticks,
    (t) => OnTick(t),
    debugLabel: 'timer',
  ),
  Subscription.msgs(() => f.getRepository<Bus>().commands),
],
```

Streams are **[StreamProvider]** thunks (`() => stream`): the scope calls them when
listeners attach, so repos and single-subscription sources are ready.

Each event → **`dispatch(Msg)`** → **`f.update`**. Scope cancels listeners on dispose.

### What subscriptions are / are not

| Subscriptions **are** | Subscriptions **are not** |
|------------------------|----------------------------|
| Producers of **`Msg` instances** | Another way to call **`f.update`** |
| Long-lived listeners (stream, timer, platform) | Part of **`view`** / `build` |
| Usually tied to scope or route lifetime | A reason to **`context.read`** state in the listener to decide updates* |

\*If the handler needs current state, **`f.read`** inside the **command**, not in the listener.

### Three legitimate homes (pick by lifetime)

| Kind | Lifetime | How | Example |
|------|----------|-----|---------|
| **Scope** | Whole app | **`AnyScope.subscriptions`** | WebSocket, connectivity, timers |
| **Route / feature** | Screen open | `AnyRunOnce` / `AnyMsgEffect` + listener child | `LoadDetail(id)`, poll while visible |
| **Widget bridge** | Explicit | `StatefulWidget` with `listen` → `dispatch`, `cancel` in `dispose` | `ClockSubscription(ticks: …)` |

`bootstrap` runs commands **once at model creation** — good for **start** (`ConnectWs`), not for
the whole listen loop unless the repository owns the loop internally.

`AnyRunOnce` / `AnyMsgEffect` fire **commands**, not raw streams — use them to **dispatch
`StartListening` / `StopListening`** or to load data when a route opens.

### Pipeline (always the same)

```
outside event (e)
    → OnSomething(e)   // Msg = Command, payload on constructor
    → context.dispatch(OnSomething(e))   // or _Scope.dispatch without context
    → void update(ModelRef f) { f.read…; f.getRepository…; f.update… }
    → context.watch rebuilds
```

Name commands like Elm messages: **`OnTick`**, **`OnSocketClosed`**, **`OnUserSignedIn`** —
one semantic event, one command type.

### Commands from three sources (same update path)

| Source | Typical API |
|--------|-------------|
| User / UI | `onPressed: () => context.dispatch(const Save())` |
| One-shot lifecycle | `AnyRunOnce(command: const LoadHome())` |
| Scope stream | `Subscription.listen(() => stream, (e) => OnEvent(e))` in `subscriptions:` |
| Manual bridge | `stream.listen((e) => context.dispatch(OnEvent(e)))` |

All three converge on **`_Scope.dispatch`** → **`f.update`**.

### Design choices

**Payload on the command, not hidden in closure.** Subscriptions should construct
`OnWsMessage(frame)` so commands stay const-friendly, testable, and logged by type.

**Debounce / coalesce in the command or repo, not in `watch`.** Bursty streams →
`OnBatchReceived(List<…>)` or repo buffers then dispatches one command.

**Errors:** failed `dispatch` rethrows; listener should `try/catch` or repo maps
failures to **`OnConnectionFailed(error)`** and update error state in **`f.update`**.

**Testing:** push events with a `StreamController`, `dispatch` expected commands, assert
`context.watch` output — no real socket required.

See [IDEAS.md](../IDEAS.md) for the unified architecture.

## Startup and mount dispatch

| API | When | `BuildContext`? |
|-----|------|-----------------|
| `AnyScope(bootstrap: […])` | Scope `initState` | No |
| `AnyRunOnce(msg: …)` | First frame after mount | Yes |
| `AnyMsgEffect(msg: …)` | Mount + when `Msg` changes | Yes |

```dart
AnyScope(
  bootstrap: [Msg.function((f) => f.update<Session>((s) => s.hydrated))],
  init: (f) => [Session.empty()],
  child: AnyRunOnce(
    command: const LoadHomeData(),
    child: const HomePage(),
  ),
);
```

Effect widgets only call `context.dispatch`; they do not subscribe unless their
`child` uses `watch` in `build`.

**`AnyMsgEffect`** compares commands with **`!=`**. Use class commands with
constructor fields for route args; avoid passing a new `Msg.function` closure
on every parent rebuild.

## App organization

```
lib/
  main.dart           # AnyScope + MaterialApp
  msg/           # one Command per file or feature
  states/
  repositories/
  features/           # widgets: watch + dispatch only
```

Keep commands **small and `const`** when possible. Pass inputs as constructor
fields (`DeleteTask(task)`).

## Example app

```sh
cd example && flutter pub get && flutter run
```

| State type | Role |
|------------|------|
| `ThemePreference` | Mutable dark mode |
| `ApplicationState` | Task form + list |
| `int` | Counter (`AnySelector` demo) |

## Testing

```sh
flutter test
```

Widget tests pump `AnyScope` and assert rebuild counts, selectors, and command
effects. Helpers: `test/support/fixtures.dart`, `scopeApp(…)`.

## Debugging

Debug mode: log name **`any.scope`** — scope tree on startup, registered
**subscriptions** (with `debugLabel`), then each dispatch:

```
[ui] IncrementCounter (v: 2, affected: [CounterState])
[subscription:ws.frames] OnFrame (v: 3, affected: [InboxState])
[bootstrap] HydrateSession (v: 1, affected: [SessionState])
```

Set subscription labels: `Subscription.listen(() => stream, map, debugLabel: 'ws.frames')`.
No state or repository values are logged.

## Migrating from 2.0.0 and earlier

| Old | New |
|-----|-----|
| `context.of<S>()` | `context.watch<S>()` |
| `context.maybeOf<S>()` | `context.maybeWatch<S>()` |
| `context.dispatch(command)` | `context.dispatch(Msg)` |
| `CommandContext` / `Ref.of` | `Ref f` + `f.read` |
| `ref.get` | `f.getRepository` |
| `ref.call<S>(fn)` | `f.update<S>(fn)` |
| `InitContext` / `Init.get` | `Init` / `f.getRepository` in `init: (f) =>` |

Undo/redo and mementos were removed in 2.0.0.

Full list: [CHANGELOG](../CHANGELOG.md).