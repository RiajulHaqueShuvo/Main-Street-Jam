# Stage 1: Project foundation

Date: 2026-12-24. Goal: a project that opens, shows two screens and moves between them. No grid and no vehicles.

## Open and run it

1. Double-click `C:\Dev\Godot\Godot_v4.7.2-stable_win64.exe`.
2. In the Project Manager press **Import**, and choose `project.godot` in this project's folder.
3. Press **F5** to run the game. Press **F8** to stop it.

## Files

| File | What it is |
|---|---|
| `project.godot` | Settings: name, portrait, 1080 x 1920, renderer, first screen |
| `scenes/main_menu/main_menu.tscn` | The main menu |
| `scenes/gameplay/game.tscn` | The game screen, still empty in the middle |
| `scripts/core/scene_router.gd` | The only script that changes screens. Remembers the level number |
| `scripts/ui/main_menu.gd` | Makes the Play button work |
| `scripts/ui/safe_area_container.gd` | Keeps buttons away from the camera cutout |
| `scripts/gameplay/game_controller.gd` | Shows the level number and goes back to the menu |
| `assets/theme/main_theme.tres` | Colors and shapes of all buttons and signs, in one place |
| `icon.svg` | Temporary icon |
| `tests/run_tests.gd` | Automatic checks |
| `.gitignore`, `.gitattributes` | Tell Git what not to save |

Godot also makes `.uid` and `.import` files. Leave them alone and do not delete them.
The `.godot` folder is only a cache.

## Nodes

A scene is a tree of nodes. Each node has one job.

**MainMenu**

| Node | Job |
|---|---|
| MainMenu (Control) | The whole screen. Has the script |
| Background (ColorRect) | Sky color |
| SafeArea (MarginContainer) | Free space around the edges |
| Layout (VBoxContainer) | Stacks its children from top to bottom |
| Logo, Spacer | Name sign, empty space |
| PlayButton, LevelsButton, SettingsButton | Levels and Settings are switched off until their stages |

**Game**

| Node | Job |
|---|---|
| Game (Node2D) | The whole screen. Has the script |
| BackgroundLayer / Background | Sidewalk color, always behind everything |
| Board / Grid, Vehicles, HintMarker | Empty places for Stage 2 and later |
| UI (CanvasLayer) | Always in front of the board |
| Hud / Rows / TopBar | MenuButton and LevelLabel |
| PlaceholderLabel | Temporary text, removed in Stage 2 |

## Signals

A signal is a message such as "I was pressed". All are connected in scripts, so nothing has to be connected by hand.

| From | Signal | Result |
|---|---|---|
| PlayButton | `pressed` | Opens the game |
| MenuButton | `pressed` | Opens the main menu |
| SceneRouter | `back_requested` (Android back, or Esc) | Game goes to the menu, menu closes the app |

## Your acceptance test

- [ ] The project opens in Godot with no red text in the Output panel
- [ ] F5 shows a tall window with the green MAIN STREET JAM sign
- [ ] Play opens a screen that says LEVEL 1
- [ ] Menu returns to the main menu
- [ ] On the game screen, Esc returns to the menu
- [ ] On the main menu, Esc closes the game
- [ ] Levels and Settings are grey and do nothing
- [ ] Making the window taller or wider never cuts off a button

If something fails, send a screenshot and the full red text.

## Automatic tests

In PowerShell, from the project folder:

```powershell
& "C:\Dev\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script res://tests/run_tests.gd
```

## Results on 2026-12-24 (this file describes the project as it was at the end of Stage 1)

- **Passed:** 29 of 29 automatic checks. Both screens were also opened in a real window on this PC, and a simulated
  click on Play opened the game screen.
- **Bug found and fixed:** the back button stayed connected to a closed game screen. A test now covers it.
- **Untested:** everything on a real Android phone, including the back button, the cutout and touch. Android export is
  not set up yet.
