# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Reduce token overhead

**Do not create pointless agents, CLI calls, or token reads that complicate your operations.**

The best way to write something is to get coding. The user will correct you if you are wrong.
Massive plans hurt the end result, because the user will break down the plan for you.

## 2. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 3. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 4. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 5. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

--

## Tool Usage Constraints
- NEVER write raw bash code blocks or create shell script wrappers to execute tasks that can be completed with specialized tools.
- You must always prioritize structured API tool calling (`Read`, `Grep`, `Glob`, `Edit`, `MultiEdit`).
- If you output terminal-friendly command chains instead of the corresponding tool parameters, the action will be blocked.
**Do not call any CLI build tools to check for completion, as it creates overhead. Let the user build the project themselves.**

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.

## Build & Run

```bash
cmake -B build -S .
cmake --build build
./build/jACK
```

Dependencies: `qt6-base-dev`, `qt6-declarative-dev`, `qml6-module-qtquick`, `qml6-module-qtquick-window`, `cmake`, `build-essential`.

## Architecture

iPod Classic UI clone — a click-wheel menu navigation system in Qt6/QML.

### C++ -> QML bridge

Three context properties are injected in `main.cpp`:

| Property | Class | Role |
|---|---|---|
| `navigationController` | `NavigationController` | Stack-based menu navigation, emits signals on state change |
| `inputController` | `InputController` | Abstract input surface (keyboard keys → click-wheel signals) |
| `platformService` | `PlatformService` | System info (time, date) |

### Menu tree

Static tree built once in `src/ui/MenuTree.cpp` via `MenuItem::addChild()`. No runtime generation. Edit that file to add/rearrange items. Each node has a `name` and optional `actionId` (leaf items).

### Navigation flow

`NavigationController` manages a stack of `MenuItem*` pointers. Key state machine:

- **Root list** — `detailViewActive = false`, `currentActionId = ""`
- **Submenu** — `detailViewActive = true`, `isSubmenuView = true`, `currentActionId = menu->actionId`
- **Leaf detail** — `detailViewActive = true`, `isSubmenuView = false`, `currentActionId = actionId`

The `MenuListModel` (exposed via `currentItems`) is repointed at the current menu's children on each push/pop — the model is always live.

### QML view structure

```
Main.qml
  └── ModelViewController.qml     ← status bar + content area
        ├── Loader A (active)     ← loads MenuView.qml or detail views
        └── Loader B (incoming)   ← ping-pongs with A on transitions
```

`ModelViewController.qml` implements an **active/incoming loader ping-pong**: two `Loader` elements swap roles on each navigation event, enabling smooth slide animations for nested submenu transitions. The `_anim` flag on each Loader controls whether its `Behavior on x` is active.

`MenuView.qml` reads from `navigationController.currentItems` and `navigationController.highlightedIndex` — all data is model-driven, so swapping the Loader source to `"MenuView.qml"` automatically shows the correct menu content.

### Detail views

Leaf action IDs map to QML files via `getDetailViewSource()` in `ModelViewController.qml`:

| Action ID | View |
|---|---|
| `action.nowPlaying` | `NowPlayingView.qml` |
| `action.about` | `AboutView.qml` |
| `action.settings.*` | `SettingsView.qml` |
| `action.spotify` / `action.settings.abc` | `MenuView.qml` (submenu) |
| default | `GenericDetailView.qml` |

### Input mapping (keyboard → click-wheel)

| Key | Action |
|---|---|
| Up/Down arrows | Menu button / Play-Pause |
| Left/Right arrows | Backward / Forward |
| Escape | Menu button |
| Enter | Rotate clockwise (scroll down) |
| Shift | Rotate counter-clockwise (scroll up) |
| Space | Select (center button) |

### Common tasks

**Add a new menu item:** Add it in `src/ui/MenuTree.cpp` via `root->addChild(...)`. If it's a leaf with a detail view, add the actionId case to `getDetailViewSource()` in `ModelViewController.qml` and create the corresponding `.qml` file.

**Add a new input source:** Wire it to `InputController::trigger*()` slots — the rest of the system is already connected.

**Swap action stubs for real logic:** Implement `ActionStub` in a new class, replace `ConsoleActionStub` in `main.cpp`.

### Key files

| File | Purpose |
|---|---|
| `src/ui/MenuTree.cpp` | Menu tree definition |
| `include/NavigationController.h` | Navigation state machine |
| `qml/ModelViewController.qml` | Root QML view, transition orchestration |
| `qml/MenuView.qml` | Reusable menu list with iPod-style highlight |
| `qml/Components.qml` | Shared QML components (marquee text, dividers, etc.) |
| `CMakeLists.txt` | Single-target CMake with `qt_add_qml_module` |