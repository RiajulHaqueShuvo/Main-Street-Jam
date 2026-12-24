# QA report

Date: 2026-12-24. Version 0.9.0. Tested on a Windows PC with Godot 4.7.2.

## Passed (automatic, on the PC)

305 checks in three groups: 56 rules and saving, 179 levels, 70 screens and play.

- Vehicles never overlap, jump or leave the grid.
- All 30 levels are valid, solvable, different, and 13% to 19% harder than the one before.
- All 30 levels were played from start to victory with simulated touch events.
- Taps, short flicks, wild swipes, a second finger, and an interrupted drag are handled.
- Several undos, undo without moves, restart, pause, and the back button.
- Damaged, empty and impossible save files. Erased progress does not come back.
- Every screen fits 16:9, 20:9, 22:9, a 3:4 tablet and a 720 pixel wide phone.
- The exported files open all 30 levels.
- The APK is signed, targets API 36, supports 16 KB pages and asks only for vibration.

## Bugs found and fixed

| Bug | Severity |
|---|---|
| Back button stayed connected to a closed game screen | High |
| The planned star rule could never give 2 stars on short levels | Medium |
| "Not enough coins" was unreadable on the edge of the board | Medium |
| The town hall clock was hidden behind the move counter | Low |

## Known issues

- Godot prints a warning about the music file when the program closes on the PC. It has no effect during play.
- Difficulty is calculated, not measured with people. Level 30 needs at least 41 moves and may be too hard for many players.
- The APK is 87 MB because it contains three processor types. A store AAB sends each phone only its own part.

## Not tested: please check on a phone

- [ ] The app installs and starts
- [ ] Dragging feels right, and small phones are readable
- [ ] Sound, music and vibration
- [ ] The camera cutout covers nothing
- [ ] Android back: closes windows, leaves screens, closes the game from the menu
- [ ] Press Home during a drag, then return
- [ ] Close the app completely. Progress is still there
- [ ] A hint in levels 25 to 30 appears within about 2 seconds
- [ ] No stutter and no strong heat after 15 minutes
- [ ] A call or notification during play

The game is not production-ready until this list passes on real phones.
