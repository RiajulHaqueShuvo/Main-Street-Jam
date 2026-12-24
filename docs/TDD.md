# Main Street Jam: Technical Design Document

Status: approved by the owner on 2026-12-24. `PROGRESS.md` says which parts are built. Game rules are in `GDD.md`.

## 1. The main idea

The game is split into two halves:

- **The board (logic)** is a small table of numbers: which vehicle is in which cell. It decides what is allowed.
- **The scene (visuals)** draws the board and listens to the finger. It never decides anything.

```
finger -> BoardView -> asks BoardState "how far can this go?"
                    -> BoardState applies the move
                    -> BoardView animates the result
```

This matters because the logic can then be tested in seconds without opening the game, and the solver,
hints and undo all use exactly the same rules as the player.

No physics engine is used. Collision means "is this cell occupied?", which is exact.

## 2. Engine settings

| Setting | Value | Why |
|---|---|---|
| Godot version | 4.7.2 stable, standard build (not .NET), pinned | 4.8 came out on 2026-12-10. 4.7.2 already has two rounds of fixes. We do not upgrade during the project without a reason |
| Renderer | Compatibility | Best choice for 2D on older phones |
| Base size | 1080 x 1920, portrait | Common phone shape |
| Stretch | mode `canvas_items`, aspect `expand` | Fills tall phones without black bars |
| Android target | API 36 | Google Play requires it for new apps since 2026-08-31 |

## 3. Folder structure

```
TrafficEscape/
|-- CLAUDE.md               project rules
|-- project.godot           created in Stage 1
|-- docs/                   these documents, hidden from Godot by .gdignore
|-- scenes/
|   |-- main_menu/          main_menu.tscn
|   |-- gameplay/           game.tscn, board.tscn
|   |-- vehicles/           vehicle.tscn (one scene for every type)
|   `-- ui/                 level_select, settings, complete_panel, hud
|-- scripts/
|   |-- core/               save_manager, audio_manager, scene_router
|   |-- gameplay/           board_state, board_view, vehicle_view, game_controller, move_history,
|   |                       parking_grid, hint_marker, place_catalog, score_rules
|   |-- levels/             level_data, vehicle_data, level_loader, level_validator, puzzle_solver, vehicle_catalog
|   `-- ui/                 one script per screen, safe_area_container
|-- data/levels/            level_001.json ... level_030.json
|-- assets/                 vehicles, backgrounds, sounds, fonts, theme (button and label styles)
`-- tests/                  run_tests.gd, test_logic, test_levels, test_flow
```

File names use `snake_case`. Class names use `PascalCase`.

## 4. Scene hierarchy

```
MainMenu (Control)                  main_menu.gd
|-- Background                      street_background.gd (sky, shops, sidewalk)
`-- SafeArea                        safe_area_container.gd
    `-- Layout: Logo, PlayButton, LevelsButton, SettingsButton

Game (Node2D)                       game_controller.gd
|-- BackgroundLayer / Background    street_background.gd
|-- Board (Node2D)                  board_view.gd
|   |-- Grid                        parking_grid.gd
|   |-- Vehicles                    vehicle scenes are added here at runtime
|   |-- HintMarker / Hand           hint_marker.gd
|   `-- Bubble                      the neighbor's line
`-- UI (CanvasLayer)
    |-- Hud                         hud.tscn, hud.gd
    |-- PausePanel
    `-- CompletePanel               complete_panel.tscn, complete_panel.gd

Vehicle (Node2D)                    vehicle_view.gd
`-- Body (Sprite2D)

LevelSelect, Settings (Control)     level_select.gd, settings.gd
```

Vehicles have no input code. `BoardView` turns the finger position into a cell and asks `BoardState`
which vehicle is there. This avoids two vehicles both reacting to one touch.

## 5. Script responsibilities

| Script | Does | Must not do |
|---|---|---|
| `board_state.gd` | Holds vehicle positions, allowed range, applies moves, detects a win | Touch any node |
| `board_view.gd` | Draws, handles dragging, animates, sends signals | Decide whether a move is legal |
| `vehicle_view.gd` | Shows one vehicle | Know about other vehicles |
| `game_controller.gd` | Runs a level: load, count moves, undo, hint, win | Draw |
| `move_history.gd` | Stack of moves for undo | Move vehicles |
| `vehicle_catalog.gd` | Type name to length and texture | |
| `level_loader.gd` | JSON file to `LevelData` | Guess missing values |
| `level_validator.gd` | Lists every problem in a level | Repair levels silently |
| `puzzle_solver.gd` | Shortest solution from any board | Touch any node |
| `save_manager.gd` | Loads and saves progress | |
| `audio_manager.gd` | Sounds and volume | |
| `scene_router.gd` | Changes screens, carries the chosen level number, reports the back button | |
| `safe_area_container.gd` | Keeps buttons away from cutouts and gesture bars | |

Only the last three are autoloads (available everywhere).

Main signals:

| From | Signal | To |
|---|---|---|
| BoardView | `move_finished(vehicle_id, from_pos, to_pos)` | GameController |
| BoardView | `exit_animation_finished` | GameController |
| GameController | `moves_changed(count)` | Hud |
| GameController | `level_completed(result)` | CompletePanel |
| SceneRouter | `back_requested` | The current screen |
| Hud | `undo_pressed`, `restart_pressed`, `hint_pressed` | GameController |

## 6. Level format

One JSON file per level:

```json
{
  "schema_version": 1,
  "id": 1,
  "grid": { "columns": 6, "rows": 6 },
  "exit": { "side": "right", "row": 2 },
  "target_id": "target",
  "optimal_moves": 3,
  "difficulty": 9.51,
  "neighbor_line": "My pie's getting cold!",
  "vehicles": [
    { "id": "target",  "type": "target_car", "column": 0, "row": 2, "orientation": "horizontal" },
    { "id": "truck_1", "type": "delivery_truck", "column": 3, "row": 0, "orientation": "vertical" },
    { "id": "taxi_1",  "type": "taxi",       "column": 3, "row": 4, "orientation": "horizontal" }
  ]
}
```

`column` and `row` are the vehicle's leftmost or topmost cell. Length is not in the file, because the type
already fixes it and two sources could disagree.

This only shows the format. `difficulty` here is an example value. The shortest solution of this board is 3 moves:
taxi right 1, truck down 3, target right 4.

The validator rejects a level when:

- a field is missing, has the wrong type or an unknown `schema_version`, vehicle type or orientation;
- two vehicles share an ID, or overlap;
- a vehicle is partly outside the grid;
- there is not exactly one target car, or it is not horizontal in the exit row;
- the target car already stands at the exit;
- `optimal_moves` differs from what the solver finds, or there is no solution. (Checked in tests, not on the phone.)

Godot reads every JSON number as a decimal (3.0). The loader accepts only whole numbers and converts them.

## 7. Solver and hints

The solver uses breadth-first search: try every board reachable in 1 move, then 2, and so on. The first
win it finds is therefore a shortest solution. It remembers boards it has seen, so it always finishes.

- **In tests:** proves each of the 30 levels can be solved and writes the verification report.
- **In the game:** solves from the current board and shows the first move.

A solution stored in the level file was rejected for hints. It stops being correct as soon as the player
makes a different move.

The search runs on a background thread and the screen shows "Thinking...", so the game never freezes. The slowest
level took about 0.2 seconds on the development PC. A weak phone will be slower. This is not measured yet.

## 8. Undo

Each move is stored as vehicle ID, old position and new position. Undo puts the vehicle back. Restart and a
new level clear the list. Undo is ignored during a drag, an animation, after a win or when the list is empty.

## 9. Save system

One file, `user://save.json`. Android keeps it private to the app, and app updates do not remove it.

```json
{
  "save_version": 1,
  "highest_unlocked_level": 4,
  "coins": 45,
  "levels": { "1": { "stars": 3, "best_moves": 3 } },
  "settings": { "sound": true, "music": true, "vibration": true }
}
```

- **Safe writing:** write `save.tmp`, read it back to check it, keep the old file as `save.bak`, then replace it.
- **Loading:** try the main file, then the backup, then start fresh. A damaged file never crashes the game.
- **Updates:** `save_version` lets a later version convert old saves.
- **When:** after a level is finished, a setting changes or coins are spent, and when the app goes to the background.
- An unfinished level is not saved. It restarts.

Uninstalling the app or clearing its data removes progress. Players can edit the file on a rooted phone,
which is acceptable for an offline game.

## 10. Assets and sound

- **Vehicles:** original drawings, saved as PNG images at 1.5 times the size on screen.
  Vertical vehicles are the same picture rotated.
- **Font:** an Open Font License font from Google Fonts.
- **Sound:** original sounds and music, created with code.
- About 8 sounds are enough: button, slide, blocked, undo, hint, engine, win, coin. One quiet music track.
- Every asset is recorded in `docs/ASSET_CREDITS.md`.

## 11. Testing and performance

| Kind | Who | What |
|---|---|---|
| Logic tests | Claude, once Godot is installed on this PC | Board, validator, solver, undo and save. Run without opening the game window |
| Level report | Claude | All 30 levels: valid, solvable, shortest solution |
| Play test in Godot | Owner | Each stage's checklist |
| Phone test | Owner | Touch, screen shape, speed, pause and resume |
| Closed test | At least 12 testers | Required by Google Play |

First logic tests to write:

- a vehicle next to a wall, next to another vehicle and with free space on both sides;
- a long slide with a blocker in the middle;
- the win position reached, and one cell short of it;
- several undos, undo with an empty history and undo after a restart;
- a missing, empty, damaged and old-version save file.

Screen shapes to check: 16:9, 20:9 and a tablet.

Performance targets on a phone with 2-3 GB of memory:

| Item | Target |
|---|---|
| Frame rate | 60 fps, never below 30 |
| Start to menu | Under 4 seconds |
| Level load | Under 0.5 seconds |
| Download size | Under 60 MB |

Nothing is redrawn or recalculated each frame unless a vehicle is moving.

## 12. Risks

| Risk | Level | Plan |
|---|---|---|
| **Name conflict.** "Traffic Escape!" already exists (Fomo Games). "Rush Hour" is a trademark connected to ThinkFun/Ravensburger's traffic puzzle. Its exact current legal scope was not confirmed | High | Solved by the new name, Main Street Jam. Finish the trademark check in `NAME_RESEARCH.md` before the logo, icon and store page are made. This is not legal advice |
| **Google Play closed test.** New personal accounts need at least 12 testers opted in for 14 days in a row before asking for production access | High | Open the account in week 1. Invite 15-20 people so a few can drop out. Start the test by 2027-01-31 |
| **60-day date** | High | Leave ads and purchases out of 1.0. English only. Keep to 30 levels |
| Android export problems found late | High | Export an empty test build to a real phone at the end of Stage 1, not in Stage 10 |
| Level design takes longer than coding | Medium | Start sketching levels during Stage 4. The solver gives quick feedback |
| Many similar games, and the US is a crowded market. The budget cannot pay for a real ad campaign | High | Compete on level quality, polish and the small-town theme. Grow through short videos and a strong store page. Do not count on quick income |
| Project folder is inside OneDrive, which may lock or duplicate Godot's cache files | Medium | Pause OneDrive while working, or move the folder to `C:\Dev\MainStreetJam` before Stage 1 |
| Signing key is lost | Medium | Use Play App Signing and keep two private backups. Never put the key in Git |
| Hint search slow on weak phones | Low | Already runs in the background. Measure on a phone |
| Level files missing from the Android build | Low | Checked: all 30 open from the exported files |

## Screen layout

`game_controller.gd` measures the space between the top rows and the bottom buttons. It then scales the shops and
the board together, so the block of 1080 x 1346 units fits. This works from 3:4 tablets to 22:9 phones.

## 13. Budget

| Item | Cost |
|---|---|
| Godot, Git, fonts, CC0 sounds | $0 |
| Google Play developer account, paid once | $25 |
| Reserve | $25 |

A Claude subscription is not included.

## 14. Sources checked on 2026-12-24

- Godot versions: https://godotengine.org/download/archive/
- Closed test rule: https://support.google.com/googleplay/android-developer/answer/14151465
- Target API rule: https://support.google.com/googleplay/android-developer/answer/11926878
- Existing app: https://apps.apple.com/us/app/traffic-escape/id6453522960
- Rush Hour trademark record: https://trademark.justia.com/771/66/rush-77166553.html

These were read through search results. Open them again before the store submission, because rules change.
