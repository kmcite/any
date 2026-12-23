# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project loosely follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Removed

- **`AnyRunOnce` / `AnyMsgEffect`** — mount-time commands use
  `AnyScope.bootstrap` or a `StatefulWidget` listener instead.
- **`Subscription`** class, **`StreamProvider`**, and per-subscription
  **`debugLabel`**.

### Changed (**breaking**)

- **`AnyScope.subscriptions`** now returns **`List<Stream<S>>`** — each stream
  emits **state-slice objects** derived from repositories (`f.getRepository`).
  Every event commits the emitted object as the new value of the slice keyed by
  its `runtimeType`; no `Msg` is dispatched. Mismatched types and stream errors
  are logged to `any.scope`, never committed.
- Subscription commits log as `[subscription] <Type> (v: N)`.

### Changed (Elm-shaped API — **breaking**)

- **`Command` → `Msg`**; **`void call(Ref f)` → `void update(ModelRef f)`**.
- **`Ref` → `ModelRef`**; **`InitRef` → `Init`**; **`StatesBuilder` → `InitBuilder`**.
- **`AnyScope.states` → `init`** — Elm **init** builder for the model.
- **`Command.function` → `Msg.function`**; **`CommandFn` → `MsgFn`**.
- **`AnyCommandEffect` → `AnyMsgEffect`** (`msg` parameter, not `command`).
- **`Subscription.commands` → `Subscription.msgs`**; default debug label `msgs`.
- **`context.send`** — alias for **`dispatch`** (Elm naming).
- Example app layout: **`app/`** (init, subscriptions), **`model/`**, **`msg/`**, **`view/`**.

### Changed (earlier unreleased)

- **`Subscription.listen` / `.msgs`** take lazy **`StreamProvider<T>`** (`() => stream`).
- **`BuildContext.of` → `watch`**, **`maybeOf` → `maybeWatch`** on
  `AnyScopeBuildContext`.
- **`Ref`** (command handle): `of` → **`read`**, `get` → **`getRepository`**,
  state `call` → **`update`**. `Command.call` takes **`Ref f`**.
- **`InitRef.get` → `getRepository`** in the `states` builder.
- **Scope runtime** (`_Scope`): `getState` → **`read`**, `updateState` → **`update`**,
  `call(command)` → **`dispatch(command)`**. **`BuildContext.call` → `dispatch`**.
  Snapshot **`versionOf` → `stateVersion`** (per-state version counter).

### Documentation

- **`README.md`**, **`doc/USAGE.md`**, **`example/README.md`** — unified API tables,
  `f` convention, lifecycle dispatch, migration from 2.0.0.

### Added

- **`material_ui`** dependency on **example** and package **dev_dependencies** — replaces deprecated `package:flutter/material.dart` (Flutter 3.47+).

### Added (earlier unreleased)

- **`Msg.function`** — ad-hoc msgs without a subclass (`MsgFn`).
- **`AnyScope.bootstrap`** — run commands when the scope is created.
- **`AnyRunOnce`** — dispatch a command once after mount (post-frame).
- **`AnyCommandEffect`** — like `AnyRunOnce`, re-runs when the command instance
  changes.
- **`Subscription`** + **`AnyScope.subscriptions`** — list of streams mapped to
  **`Command`**; scope listens and **`dispatch`**es; cancel on dispose.
- **Debug logs** tag dispatch channel: `[ui]`, `[bootstrap]`,
  `[subscription:<debugLabel>]`; subscription tree on scope start.

## [2.0.0] — 2026-11-17

### Added

- `CHANGELOG.md` and expanded documentation (`README.md`, `doc/USAGE.md`,
  `example/README.md`).
- Library split into `lib/*.dart` parts with tests mirrored under `test/`.
- In-place **mutable state** updates notify subscribers (same instance re-commit).

### Changed

- **`CommandContext` → `Ref`** — handle passed to `Command.call` (`of`, `get`,
  `call` for state commits). Widget APIs still use `BuildContext`.
- **`InitContext` → `InitRef`** — repository lookup in `states: (f) => …`.
- **Implementation layout** — `lib/utils/any.dart` replaced by `part` files
  (`binding`, `command`, `scope`, `any_scope`, `selector`, `context`,
  `logging`).
- Example app uses class-based `Command` types only.

### Removed

- Memento and undo/redo: `ScopeMemento`, `HistoryState`, `Record`, `Undo`,
  `Redo`, and `save` / `saveOnly` / `restore`.
- Functional command dispatch (`CommandFn`, `context.run`).

## [1.1.0] — 2026-11-17

### Added

- `AnyScope` with versioned, type-keyed state and repository `Binding`
  (eager and lazy).
- `Command` / `CommandContext` for synchronous and asynchronous updates.
- `BuildContext` extensions: `of`, `read`, `maybeOf`, `call`.
- `AnySelector` for slice-based rebuilds.
- Undo/redo via `HistoryState`, `Record`, `ScopeMemento` (removed in 2.0.0).
- Debug logging under the `any.scope` developer log name.
- Example tasks app and widget tests.

[Unreleased]: https://github.com/kmcite/any/compare/v2.0.0...HEAD
[2.0.0]: https://github.com/kmcite/any/compare/v1.1.0...v2.0.0
[1.1.0]: https://github.com/kmcite/any/releases/tag/v1.1.0