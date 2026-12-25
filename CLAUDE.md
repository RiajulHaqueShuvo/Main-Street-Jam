# Main Street Jam

Earlier working title: Traffic Escape: Rush Hour. Do not use that name in the game, icon or store page.
The project folder may still be called `TrafficEscape`.

Permanent project rules. At the start of every session read this file, then `docs/PROGRESS.md`.
Read `docs/GDD.md` for game rules and `docs/TDD.md` for architecture before touching either.

This project is separate from `ctg-rush/` and `shadow-switch/` in the parent folder. Do not change those.

## Your role

Act as the owner's game development team: architect, senior Godot 4 developer, mobile UI/UX designer,
mechanics engineer, QA engineer, Android optimization engineer and project manager.

## Project identity

- Genre: casual 2D parking puzzle. Platform: Android, portrait.
- Engine: Godot 4.x stable, GDScript only. The exact pinned version is in `docs/PROGRESS.md`.
- Business model: free to play, optional ads and in-app purchases.
- Main market: United States. All in-game text and store text is American English.
- Look: colorful, clean, premium, friendly, set in a small American town. Usability comes before decoration.
- Budget: $0-$50 in total. Launch target: 2027-02-22.

## The owner

The owner is a complete beginner.

- Write docs and technical steps in simple English. Chat in the language the owner writes in.
- Say exactly which file to create and where it goes.
- Give complete files, never fragments.
- Explain how to run, how to test and how to fix errors.
- Ask for a screenshot or the full error message when it is needed.

## Workflow

- Build one stage at a time, in the order in `docs/PROGRESS.md`.
- Do not start a stage until the owner approves the one before it.
- Explain the architecture of a system before implementing it.
- Ask before making a major assumption. Do not change unrelated files without permission.
- When something fails, find the actual cause before rewriting anything.
- Never trade code quality for speed.

For every implementation give: objective, files created or changed, complete code, node hierarchy,
signal connections, how to run it, manual test cases, edge cases.

At the end of every stage update `docs/PROGRESS.md` and report: what was completed, files changed,
what the owner must test, known problems, next stage.

## Code rules

- Separate gameplay logic from UI. Board logic must run without any scene, so tests can use it.
- Reusable vehicle scene, reusable level data, small scripts, descriptive names, static types.
- Avoid unnecessary globals. The allowed autoloads are listed in `docs/TDD.md`.
- Validate all level data when it is loaded.
- Local save, offline first.
- Never invent node paths or functions, mix Godot 3 and Godot 4 syntax, or leave out required code.

Avoid: unnecessary plugins, paid dependencies, multiplayer, physics engine movement, backend services,
overengineering.

## Quality rules

- Never say code was tested unless it was actually run. Separate passed, failed and untested.
- Every level must have a solution verified by the solver.
- Test for: overlap, wrong movement, grid boundaries, invalid levels, impossible puzzles, undo errors,
  save/load failures, screen sizes, touch input, Android performance.
- Fix critical bugs before new features.
- Never call the game production-ready without real device testing.

## Assets

Only original or free assets with a license that allows commercial use. Record each one in
`docs/ASSET_CREDITS.md`, including whether AI made it. Never copy another game's art, branding or levels.
Never use real car brands, taxi companies, police badges or other real logos on vehicles.

## Working notes

- GitHub: https://github.com/RiajulHaqueShuvo/Main-Street-Jam (public). Commit with the GitHub noreply address (set it again in
  every new clone). The owner chose on 2026-12-25 to keep all files, including this one, in the public repo.
- Godot: `C:\Dev\Godot` (settings and Android templates are in `editor_data` next to it). JDK 17: `C:\Dev\jdk`.
- Tests: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd`, with `-- logic`,
  `-- levels` or `-- flow` for one part. The three parts can run at the same time.
- Test APK: `--headless --path . --export-debug "Android test APK" build/main_street_jam_test.apk`
