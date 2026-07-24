# IpodUI — Code Reference

Ground-zero architecture: Input → Navigation → UI → Action Stub.
Each layer only knows about the layer directly below it via signals/slots
or exposed properties — never concrete implementations above it.

---

## MenuItem.h

Plain (non-QObject) data structure describing one node in the menu tree.
Owned via `std::unique_ptr` chains, built once at startup, never mutated
at runtime except by future features (not yet implemented).

### struct MenuItem
| Member | Type | Description |
|---|---|---|
| `name` | `QString` | Display label shown in the menu list |
| `actionId` | `QString` | Identifier passed to `ActionStub::invoke()`. Empty for non-leaf items. |
| `parent` | `MenuItem*` | Raw non-owning pointer to parent node. `nullptr` for root. |
| `children` | `std::vector<std::unique_ptr<MenuItem>>` | Owned child nodes. Empty = leaf. |

| Method | Description |
|---|---|
| `bool hasChildren() const` | True if this node is a submenu (has entries), false if it's a leaf/action. |
| `MenuItem* addChild(name, actionId = "")` | Constructs and appends a child, returns a raw observer pointer to it. |

### `std::unique_ptr<MenuItem> buildMenuTree()`
Defined in `MenuTree.cpp`. **Edit this function directly** to add/rename/rearrange
menu items — this is the single source of truth for menu structure. No other
file needs to change to add a new leaf or submenu.

---

## ActionStub.h / ActionStub.cpp

Interface boundary between Navigation and real application logic (Spotify,
Settings, etc.). Nothing above this layer should ever know which concrete
implementation is active.

### class ActionStub (abstract)
| Method | Description |
|---|---|
| `virtual void invoke(const QString& actionId) = 0` | Called when a leaf menu item is selected. `actionId` matches the string set in `buildMenuTree()`. |

### class ConsoleActionStub : public ActionStub
Ground-zero implementation. `invoke()` just `qDebug()`-logs the actionId.
**Replace or subclass this** when wiring real Spotify/Settings logic —
swap the instance passed into `NavigationController`'s constructor in `main.cpp`.

---

## MenuListModel.h / MenuListModel.cpp

`QAbstractListModel` adapter exposing the children of whatever menu node is
currently active to QML's `ListView`. Does not own the `MenuItem`s — it holds
a non-owning pointer to whichever vector `NavigationController` currently
points it at.

### enum Roles
| Value | QML role name | Maps to |
|---|---|---|
| `NameRole` | `name` | `MenuItem::name` |
| `HasChildrenRole` | `hasChildren` | `MenuItem::hasChildren()` |
| `ActionIdRole` | `actionId` | `MenuItem::actionId` |

### Methods
| Method | Description |
|---|---|
| `void setItems(const std::vector<std::unique_ptr<MenuItem>>* items)` | Repoints the model at a new set of children (e.g. after navigating into a submenu). Calls `beginResetModel()`/`endResetModel()` internally — **always use this method rather than mutating the model directly.** |
| `MenuItem* itemAt(int row) const` | Returns the `MenuItem*` for a given row, or `nullptr` if out of range. Used by `NavigationController` to resolve what "select" means. |
| `rowCount() / data() / roleNames()` | Standard `QAbstractListModel` overrides — implement these for any future custom model, they're required by Qt's model/view contract. |

---

## InputController.h / InputController.cpp

Abstracts *any* input source (currently keyboard, later click wheel) into
five semantic signals. **Nothing downstream should ever depend on how these
signals get triggered.**

### Slots (called by input sources)
| Slot | Trigger source today |
|---|---|
| `triggerUp()` | ↑ key |
| `triggerDown()` | ↓ key |
| `triggerBack()` | ← key |
| `triggerSelect()` | → key or Enter |
| `triggerMenu()` | Esc key |

### Signals (consumed by NavigationController)
`up()`, `down()`, `back()`, `select()`, `menu()` — each slot above just
re-emits the corresponding signal with no extra logic. This layer exists
purely so click-wheel code can later call `triggerUp()` etc. directly
without QML ever changing.

---

## NavigationController.h / NavigationController.cpp

Owns the current position in the menu tree (a back-stack of `MenuItem*`)
and the currently-highlighted row. This is the only class that touches
both `MenuItem` and `MenuListModel`.

### Constructor
```cpp
NavigationController(MenuItem* root, ActionStub* actionStub, InputController* input, QObject* parent = nullptr)
```
Connects all five `InputController` signals to its own slots and calls
`enterMenu(root)` to initialize at the top level. `actionStub` is
constructor-injected (not a singleton) so tests or alternate builds can
supply a different implementation.

### Q_PROPERTY (QML-visible)
| Property | Type | Notes |
|---|---|---|
| `currentItems` | `MenuListModel*` | The list QML's `ListView` binds to. Changes (`currentItemsChanged`) whenever you enter/exit a submenu. |
| `highlightedIndex` | `int` | Read/write. QML reads it for highlight styling; C++ writes it in response to up/down navigation. |

### Slots (connected to InputController)
| Slot | Behavior |
|---|---|
| `navigateUp()` | Decrements highlight, wraps to last row at index 0. |
| `navigateDown()` | Increments highlight, wraps to row 0 at the end. |
| `navigateBack()` | Pops the back-stack (no-op at root), restores highlight to the item you came from. |
| `navigateSelect()` | If highlighted item has children → `enterMenu()`. If it's a leaf → `actionStub->invoke(actionId)`. |
| `navigateMenu()` | Jumps straight back to the root menu (iPod "Menu" button behavior), regardless of depth. |

### Private
| Method | Description |
|---|---|
| `void enterMenu(MenuItem* menu)` | Pushes `menu` onto the back-stack, repoints the model at its children, resets highlight to 0. Central chokepoint for "moving into a submenu" — reuse this for any future "jump to menu X" feature. |

---

## main.cpp

Composition root. Order matters:
1. Build the menu tree (`buildMenuTree()`)
2. Construct `ConsoleActionStub`, `InputController`, `NavigationController` (in that dependency order)
3. Register `inputController` / `navigationController` as QML context properties
4. Load `Main.qml` via `engine.loadFromModule("IpodUI", "Main")`

**To swap the action backend**: change the `ConsoleActionStub actionStub;` line
to construct your real implementation instead — no other file changes.

---

## qml/Main.qml

Top-level fixed-resolution (320×240) fullscreen window. Contains a
`FocusScope` that maps keyboard events to `inputController.trigger*()`
calls — **this block is the only thing that changes when click-wheel
input replaces keyboard dev-input.** Hosts a single `MenuView`.

| Key | Calls |
|---|---|
| ↑ | `inputController.triggerUp()` |
| ↓ | `inputController.triggerDown()` |
| ← | `inputController.triggerBack()` |
| → / Enter | `inputController.triggerSelect()` |
| Esc | `inputController.triggerMenu()` |

---

## qml/MenuView.qml

`ListView` bound to `navigationController.currentItems`, with
`currentIndex` bound to `navigationController.highlightedIndex`. The
`delegate` renders `name` (role from `MenuListModel`) and a `>` indicator
when `hasChildren` is true. **Contains zero logic** — purely a rendering
of whatever `NavigationController` currently exposes. All future visual
styling (iPod chrome, fonts, icons, animations) belongs here or in new
QML files, never in C++.

---

## Extension points (where future features plug in)

| Feature | Where to add it |
|---|---|
| Real Spotify logic | New `ActionStub` subclass, swapped in `main.cpp` |
| Click wheel input | New code calling `InputController::trigger*()` slots — zero QML/Navigation changes |
| "Now Playing" live state | Likely a new `Q_PROPERTY`/`Q_INVOKABLE` on a dedicated `PlaybackController`, exposed as its own context property |
| Visual/iPod-styling | `qml/MenuView.qml` and `qml/Main.qml` only |
| Persisted settings | New `MenuItem` actionIds + new `ActionStub` branches; no architecture change needed |