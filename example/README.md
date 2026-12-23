# Example — Elm layout

Runnable tasks demo (`flutter run` from this directory).

## Folders

| Path | Elm role |
|------|----------|
| `lib/main.dart` | `runApp(AnyScope(…))` |
| `lib/app/init.dart` | **init** — seed model from repos |
| `lib/app/subscriptions.dart` | **subscriptions** |
| `lib/model/` | Model slices (`ApplicationState`, …) |
| `lib/msg/` | **Msg** types (`OnPutTask`, `OnThemeTick`, …) |
| `lib/view/` | **view** widgets |
| `lib/repositories/` | Capabilities (not watched directly) |

## Msgs (sample)

| Msg | Effect |
|-----|--------|
| `OnToggleDark` | `f.update<ThemePreference>` (in-place) |
| `OnCount` | `f.update<int>` via `TasksRepository` |
| `ThemeRepository.modeTicks` | Subscription: `Stream<ThemeMode>` cycles theme |
| `OnPutTask` / `OnDeleteTask` / `OnTaskInput` | Task list CRUD |

## Run

```sh
flutter pub get
flutter run
```

Debug: DevTools filter **`any.scope`** for init tree, subscription count, `[subscription]` commits.