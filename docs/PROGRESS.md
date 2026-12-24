# Progress

Last updated: 2026-12-24

**Current state:** the game is complete on the PC, with 30 levels. An Android test APK was built. It has not run on a phone yet.
**Godot version:** 4.7.2 stable, in `C:\Dev\Godot`.

## Roadmap

60 days from 2026-12-24 ends on 2027-02-22.

| Stage | Work | Status |
|---|---|---|
| 0-1 | Design, project foundation | Done |
| 2-5 | Grid, dragging, collision, exit | Built, automatic tests pass |
| 6 | 30 levels and solver | Built, automatic tests pass. Needs real players |
| 7-8 | Undo, hints, saving | Built, automatic tests pass |
| 9 | Screens, art, sound, tutorial | Built. The owner has not judged sound and look yet |
| 10a | Android test APK | Built. Not run on a phone |
| 10b | Phone test and fixes | Not started. Needs the owner's phone |
| 10c | Signed AAB, store page, privacy policy | Not started |
| 10d | Closed test: 12 testers, 14 days. Start by 2027-01-31 | Not started |
| 10e | Production access, review, launch | Not started |

See `QA_REPORT.md` for what is tested and `RELEASE_CHECKLIST.md` for what is left.

## Owner's tasks

- [x] Approve the design
- [ ] Play the game in Godot (F5), all 30 levels if possible
- [ ] Install the test APK on a phone and follow `QA_REPORT.md`
- [x] Choose the name: Main Street Jam
- [ ] Finish the trademark check (see `NAME_RESEARCH.md`)
- [x] Install Godot 4.7.2, standard build
- [ ] Decide whether the project moves out of OneDrive
- [ ] Have an Android phone and USB cable ready
- [ ] Open a Google Play developer account in week 1 ($25, identity check)
- [ ] Find 15-20 people with Android phones for the closed test
- [ ] Optional: install GitHub Desktop (Git is already installed)

## Decisions

| Date | Decision | Status |
|---|---|---|
| 2026-12-24 | 6x6 grid, target car horizontal, exit on the right, JSON level files | Set by owner |
| 2026-12-24 | 30 levels, each about 15% harder than the one before, first 5 gentle | Set by owner |
| 2026-12-24 | Made for players in the United States, not Bangladesh-themed | Set by owner |
| 2026-12-24 | Name: Main Street Jam. Theme: small American town | Set by owner |
| 2026-12-24 | Exit always in row 2, any slide counts as one move | Approved |
| 2026-12-24 | Hints solved from the current board, not from a stored solution | Approved |
| 2026-12-24 | Board logic separate from scenes, no physics engine | Approved |
| 2026-12-24 | No ads or purchases in 1.0, coin numbers as in the GDD, audience 13 and over | Approved |
| 2026-12-24 | Look of `mockups/game_screen.png` | Approved |

## Known bugs

None known. Nothing has been tested on a phone yet.
