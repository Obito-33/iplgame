# JESUS TYSON 2027

An original, unofficial cricket game project built with Godot 4.8 and GDScript.

## Phase 2 — Multiplayer Participation (updated; validation pending)

Implemented and verified on the local game client:
- Team-specific participant registration with a limit of 1–6 members.
- Add and remove participant names, with duplicate-name prevention.
- Three playing formats: full-match rotation, shared 10-over batting/bowling, and separate batting/bowling.
- Match-number-based assignment preview and participant rotation.
- Owner-PIN-gated manual player assignment for Option 2 (overs 1–10 / 11–20) and Option 3 (full batting / full bowling).
- Automated checks for six-member registration, maximum-member enforcement, and PIN-gated assignment controls.
- Save and reload team participation setup in the local `user://team_participation.json` file.
- Automated logic test and scene smoke test in GitHub Actions.
- Manual Godot 4.8 checks for all three formats, rotation, the six-member limit, save, and reload.

Notes:
- The owner PIN is a local convenience lock only; a PIN embedded in a client game is not secure authentication against someone with access to the game files.
- Each franchise is configured separately by selecting that team in the existing team-selection flow.
- Options 2 and 3 require at least two registered participants.
- This is local-device setup only. Online accounts, invitations, and cross-device synchronization belong to the online multiplayer phase.

## Phase 1 — Foundation (complete)

Implemented:
- Godot 4.8 project configuration and main-menu launch scene.
- Cinematic stadium-themed main menu foundation.
- Ten-team selection screen.
- Team-colour front/back jersey concept preview.
- Team selection persistence when returning from the jersey preview.
- IPL 2027 game-roster dataset supplied for this project: 10 teams and 247 player entries.
- Player squad screen with All / Retained / Unconfirmed filters and name search.
- Player profile panel, jersey preview, and photo fallback.
- Source-aware fields for roles, jersey numbers, player styles, biography, career statistics, and photo attribution.
- Godot headless validation and automated scene / player-selection checks in GitHub Actions.

## Data coverage

The 184 retained entries are aligned to the official IPL 2027 retention announcement. The remaining 63 entries are marked `unconfirmed`; they are not represented as auction purchases. The IPL 2027 mini-auction is scheduled for December 16, 2026, so auction outcomes must not be pre-filled.

At the latest validation:
- 247 players across 10 teams.
- 247 role labels with source references.
- 180 jersey-number entries with source references.
- 211 players with both batting and bowling styles and source references.
- 89 players with at least one sourced biography field; 9 have all three tracked biography fields.
- 63 players with sourced matches, runs, and wickets.
- 182 player portrait URLs after removing a broken image link; photo availability is checked separately in CI.

Missing information is intentionally left unverified rather than guessed. Player data may need updating before a public release. Confirm image licensing and attribution rights before distributing the game.

## Open the project

Open the repository root folder in Godot 4.8. The project file is `project.godot`.

## Current scope

Phase 1 is complete. Phase 2's six-member and owner-assignment update is awaiting automated and manual validation. Full match gameplay, fixtures, tournament administration, online multiplayer, commentary, and release builds are not implemented yet.

## Disclaimer

This is an unofficial fan-made cricket game project. It is not affiliated with or endorsed by the IPL, BCCI, or any cricket franchise.
