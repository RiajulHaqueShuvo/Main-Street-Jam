# Main Street Jam: Game Design Document

Status: approved by the owner on 2026-12-24.

## 1. Vision and audience

A calm, colorful puzzle for players in the United States. Main Street of a small American town is
jammed. The player slides taxis, pickups, school buses and delivery trucks out of the way so a neighbor's car can
get out.

- Audience: casual players aged 13 and over, on low-cost and mid-range Android phones.
- One level takes about 1 to 3 minutes. It works offline and can be played with one hand.
- What makes it different: careful handmade levels, polish, and a small town with neighbors who say short, funny lines.
  Parking puzzles are very common in US stores, so an ordinary parking game would not stand out.

Aiming at children under 13 would bring in Google Play's extra Families rules, so we do not target them.

## 2. Core loop

1. Pick a level.
2. Study the board.
3. Slide vehicles to open a path.
4. The target car drives out of the exit.
5. Get stars and coins. The next level unlocks.

There are no lives and no timer. The player cannot lose, only undo, restart or ask for a hint.

## 3. Grid

- 6 columns and 6 rows.
- A cell is written (column, row). Both count from 0. (0, 0) is the top-left cell.
- Columns grow to the right and rows grow downward, the same as Godot's screen coordinates.
- The exit is on the right side of row 2, the third row from the top, in all 30 levels.

## 4. Vehicles

All vehicles are 1 cell wide.

| Type | Length | Notes |
|---|---|---|
| Neighbor's car (target) | 2 | A red convertible. Always horizontal, always in row 2, always a bright color no other vehicle uses |
| Car | 2 | Blue, purple, white or pink |
| Taxi | 2 | Yellow, with a roof sign |
| Pickup | 2 | Open bed at the back |
| School bus | 3 | Orange-yellow, rounded front |
| Delivery truck | 3 | Blue cab, red stripe |
| Moving truck | 3 | Green cab, green stripe |

No real car brands, company logos or police badges.

Types differ only in length and look. They all follow the same movement rules.

**Places.** The background changes every 5 levels: diner corner (1-5), farmers market (6-10), town square
(11-15), fall festival (16-20), winter lights (21-25), parade day (26-30). Only the picture and neighbor lines change, never the rules.

## 5. Movement rules

1. A horizontal vehicle moves only left and right. A vertical vehicle moves only up and down. Nothing turns.
2. The player drags a vehicle. It follows the finger, but only as far as the free cells allow.
3. On release it snaps to the nearest cell.
4. It can move several cells in one drag if every cell on the way is empty.
5. It can never overlap, jump over another vehicle or leave the grid. Only the target car leaves, through the exit.
6. One drag that ends in a different cell counts as **one move**, however far it went.
7. A tap, or a drag that returns to the starting cell, counts as no move.
8. Only one vehicle moves at a time. A second finger is ignored.

## 6. Exit and victory

- The level is won when the target car reaches the last two cells of row 2, (4, 2) and (5, 2).
- To get there every cell between it and the exit must be empty. This follows from the movement rules.
- Input is then locked, the car drives off the screen by itself, and the completion screen appears.
- Victory can happen only once per attempt.

**Stars**, compared with the solver's shortest solution:

| Stars | Moves used |
|---|---|
| 3 | Shortest solution plus 1, or plus 10% on long levels |
| 2 | Shortest solution plus 3, or 1.5 times the shortest solution, whichever is more |
| 1 | Any finish |

The best matching row wins. Stars never block progress.

## 7. Difficulty

There are 30 levels. The first five are gentle. Every level is about 15% harder than the one before
(measured steps: 13% to 19%).

**How difficulty is measured:** shortest solution x log2(boards that can be reached in fewer moves + 1). In words: how many
moves are needed, multiplied by how confusing the choices are. `LEVEL_REPORT.md` lists every level.

| Levels | Shortest solution |
|---|---|
| 1-5 | 2-3 moves |
| 6-10 | 3-4 moves |
| 11-15 | 4-6 moves |
| 16-20 | 7-10 moves |
| 21-25 | 12-21 moves |
| 26-30 | 22-41 moves |

This number is a computer's estimate. Real players must still confirm that the levels feel right.

**How the levels were made:** starting layouts were drawn by hand. A tool then added, removed or replaced one vehicle at a time and
measured each result, and picked the boards that fit the 15% steps. Boards were not made by random generation, and
none were copied on purpose from another game. They have not been compared with other games' level lists.

## 8. Undo, hints, coins and unlocking

- **Undo:** free, no limit, back to the start of the level. It lowers the move counter by one.
- **Restart:** free, clears the history.
- **Hint:** highlights one vehicle and shows where to move it. The player still makes the move.
  - The hint is worked out from the *current* board, so it is right even after the player has gone off the
    original solution.
  - The first hint in each level is free, once. After that a hint in that level costs 20 coins.
- **Coins:** 10 for the first finish of a level, plus 5 for the first time 3 stars are reached.
- **Unlocking:** finishing a level unlocks the next one.

## 9. Screens (portrait)

| Screen | Contents |
|---|---|
| Main menu | Logo, large Play button (continues the next level), Levels, Settings |
| Level select | 30 buttons, one row of 5 for each place, with number, stars and lock |
| Game | See below |
| Complete | Stars, moves, coins earned, Next, Replay, Levels |
| Settings | Sound, music, vibration, reset progress with confirmation, credits, privacy policy |

A picture of the game screen is in `mockups/game_screen.png`. It is a design proposal, not a screenshot of the game.
The level in it was checked with the solver: 5 moves.

Game screen from top to bottom:

```
+--------------------------+
| Pause   Level 7   Coins  |   top bar
|     Moves 5   Best 9     |
|                          |
|   +------------------+   |
|   |                  |   |
|   |    6 x 6 board   |=> |   exit in row 2
|   |                  |   |
|   +------------------+   |
|                          |
|  Undo   Restart   Hint   |   within thumb reach
+--------------------------+
```

- The board is as wide as the screen allows. Extra height on tall phones goes above and below it.
- Buttons are at least 48 dp. Content stays clear of camera cutouts and gesture bars.
- Tutorial: level 1 shows a moving hand, level 2 shows one line of text. No long instructions.
- The Android back button goes back one screen, and pauses during a level.

Art direction: top-down vehicles with a clean outline, soft shadow and strong flat colors on a calm
grey road. Shape must identify a vehicle as well as color does, for color-blind players.

## 10. Decisions

| # | Question | Decision | Why |
|---|---|---|---|
| 1 | Name | **Decided: Main Street Jam** | Chosen by the owner on 2026-12-24 |
| 2 | Ads and purchases in version 1.0 | Leave them out, add in 1.1 | Both need third-party Android plugins and extra store forms. Launching without them protects the date |
| 3 | Coins | Keep, using the numbers in section 8 | Gives finishing a level a reward and gives extra hints a price |
| 4 | Theme | **Decided: small American town** | Chosen by the owner on 2026-12-24 |
| 5 | Audience | 13 and over | Avoids the Families rules |

The owner approved all five on 2026-12-24. Name checks are in `NAME_RESEARCH.md`.

## 11. Not in version 1.0

Multiplayer, accounts, online saves, leaderboards, daily rewards, vehicle skins, level editor,
random levels, other languages, iOS.
