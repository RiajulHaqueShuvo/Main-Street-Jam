# Progress

Last updated: 2026-12-24

**Current state:** Stage 1 is built and its automatic tests pass. Waiting for the owner's test and approval. See `stages/STAGE_1.md`.
**Godot version:** 4.7.2 stable, in `C:\Dev\Godot`.

## Roadmap

60 days from 2026-12-24 ends on 2027-02-22. The 14-day closed test takes up part of that, so the game must be
ready for testers by 2027-01-31.

| Stage | Work | Target end | Status |
|---|---|---|---|
| 0 | Design documents | 2026-12-26 | Approved 2026-12-24 |
| 1 | Project foundation | 2026-12-30 | Built, waiting for the owner's test |
| 1b | First Android test export to a real phone | 2026-12-30 | Not started. Needs Android tools, export templates and a phone |
| 2 | 6x6 grid and vehicle placement | 2027-01-02 | Not started |
| 3 | Dragging and movement | 2027-01-05 | Not started |
| 4 | Collision detection | 2027-01-08 | Not started |
| 5 | Exit and victory | 2027-01-10 | Not started |
| 6 | 20 levels and solver | 2027-01-17 | Not started |
| 7 | Undo and hints | 2027-01-20 | Not started |
| 8 | Save and progression | 2027-01-23 | Not started |
| 9 | UI, art, sound, tutorial | 2027-01-29 | Not started |
| 10a | Android QA, upload for closed test | 2027-01-31 | Not started |
| 10b | Closed test (14 days) and fixes | 2027-02-14 | Not started |
| 10c | Ask for production access, Google review, launch | 2027-02-22 | Not started |

The schedule has almost no spare time. Google's review time is outside our control. If a stage slips, cut polish
before cutting testing.

## Owner's tasks

- [x] Approve the design
- [ ] Do the acceptance test in `stages/STAGE_1.md`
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
| 2026-12-24 | 6x6 grid, target car horizontal, exit on the right, 20 handmade levels, JSON level files | Set by owner |
| 2026-12-24 | Made for players in the United States, not Bangladesh-themed | Set by owner |
| 2026-12-24 | Name: Main Street Jam. Theme: small American town | Set by owner |
| 2026-12-24 | Exit always in row 2, any slide counts as one move | Approved |
| 2026-12-24 | Hints solved from the current board, not from a stored solution | Approved |
| 2026-12-24 | Board logic separate from scenes, no physics engine | Approved |
| 2026-12-24 | No ads or purchases in 1.0, coin numbers as in the GDD, audience 13 and over | Approved |
| 2026-12-24 | Look of `mockups/game_screen.png` | Approved |

## Known bugs

None known. Nothing has been tested on a phone yet.
