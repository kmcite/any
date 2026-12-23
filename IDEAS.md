# Ideas

Backlog and **target architecture** for **any**. Shipped items move to
[CHANGELOG.md](CHANGELOG.md); patterns for today live in [doc/USAGE.md](doc/USAGE.md).

---

## The model (Elm)

**any** is Elm for Flutter: **scope model is truth**, **repositories are
capabilities**, **UI and streams send `Msg`**, **only `ModelRef.update` writes truth**.

### Roles

| Role | API |
|------|-----|
| **Model** | `init: (f) => [Object, …]` (one per `runtimeType`) |
| **Msg** | `class OnX extends Msg` + payload fields |
| **update** | `void update(ModelRef f)` → `f.update<S>` only |
| **view** | `context.watch` / `AnySelector` |
| **subscriptions** | `List<Stream<S>>` on `AnyScope` — event *is* the new slice |
| **Capabilities** | `Binding` → `f.getRepository<R>()` |

### Program shape

```
AnyScope
├── repositories: [ Binding(R), Binding.lazy(…) ]
├── init: (Init f) => [ … ]           # model at t=0
├── bootstrap: [ Msg, … ]            # one-shot msgs at creation
├── subscriptions: (f) => [ Stream<S>, … ]  # event commits slice S
└── child → view
```

```
outside event → OnSomething(payload) → dispatch/send
    → Msg.update(ModelRef f) → f.update<S> → watch rebuilds

subscription stream ──► Stream<S> event ──► commit slice S ──► watch rebuilds
```

### Invariants

1. Truth only in **init**-registered model objects.
2. Mutations only in **`Msg.update`** (`f.update`) or via **subscription streams**
   that emit whole state-slice objects.
3. Drivers carry no logic: UI **`send`/`dispatch`** msgs; subscription streams
   emit ready-made state values — never `f.update` in listeners.
4. **`Init`** seeds model; it does not subscribe or update.

### Open questions

- Subscriptions same tick as **bootstrap** vs after first frame?
- App pause/resume for all subscriptions?
- Drop **`context.read`** to force msgs for handlers?

---

## Backlog

- Undo/redo, DevTools inspector, nested scopes, test helpers, optional codegen.

## Your ideas

<!-- Add below -->