# JESUS TYSON 2027

An original, unofficial cricket game project built with Godot 4.8 and GDScript.

## Phase 2 — Participation & Match Presentation (preview implementation; gameplay integration pending)

Implemented; the latest owner-only editing and automatic rotation changes are awaiting fresh CI and manual validation:
- Team-specific participant registration with a limit of 1–6 members.
- Add and remove participant names, with duplicate-name prevention.
- Three playing formats: full-match rotation, shared 10-over batting/bowling, and separate batting/bowling.
- Match-number-based rotation for Option 1, Option 2 (both shared-over roles), and Option 3 (batting and bowling roles).
- Owner-PIN-gated editing for participant add/remove, playing format, match number, manual assignments, and saving changes.
- Automated regression checks for wrong/correct PIN, six-member registration, all three rotation formats, lock enforcement, save/reload, and franchise data separation.
- Save and reload team participation setup in the local `user://team_participation.json` file.
- Automated logic test and scene smoke test in GitHub Actions.
- The latest owner-only and rotation changes require a fresh manual Godot 4.8 pass after the automated workflow completes.
- Match Experience preview scene with English and Tamil on-screen commentary captions.
- Original procedural DJ loop and crowd-cheer sound effects, with an in-game music toggle.
- Separate four-run and six-run boundary events, animated cheer-squad graphic, and victory fireworks presentation.
- Match-event preview controls for single, four, six, wicket, and win events; regression tests cover scoring, language captions, and victory lockout.

Notes:
- On first use, the first person to create the owner PIN becomes the local owner; only a salted hash is stored in the local user data folder. Protect first-time setup and the device: this is a local convenience lock, not secure authentication against someone with access to game files.
- Each franchise is configured separately by selecting that team in the existing team-selection flow.
- Options 2 and 3 require at least two registered participants.
- This is local-device setup only. Online accounts, invitations, and cross-device synchronization belong to the online multiplayer phase.

## Realistic character pipeline — first implementation milestone

- Added `scripts/cricket_character.gd`, a reusable character wrapper for imported humanoid scenes.
- It rejects models without a Godot `Skeleton3D`, fewer than 15 bones, or an `AnimationPlayer`.
- It detects available idle, walk, run, batting, bowling, celebration, and catching clips by clip-name aliases.
- Runtime callers can use `play_action("bat")`, `play_action("bowl")`, etc. only when a matching clip exists.
- The current downloaded GLBs are intentionally not used: inspection found one joint and one animation channel with unknown targets. They do not meet the controller's minimum rig requirements.
- This is infrastructure only. A verified cricket-specific rig and suitable animation clips must be sourced and manually inspected before realistic character gameplay can be claimed.

## Phase 3 — 3D Match Gameplay (prototype started)

First playable 3D foundation added:
- Procedurally generated 3D cricket ground, pitch, grandstands, crease markings, stumps, batter, bowler, fielders, ball and camera.
- Delivery control with BOWL and SWING buttons, plus Enter / Space keyboard controls.
- Timing-based batting prototype with 1, 2, 4 and 6 run outcomes.
- Wicket handling, score/over display, two-over test innings, and innings reset.
- Team participation screen now opens the 3D match and passes the selected team and participant setup.
- Automated scene startup and gameplay regression test added to GitHub Actions.

This is an early playable prototype, not yet a finished realistic cricket simulation. The optional downloaded GLB assets are currently used only for the batter and bowler; fielders still use placeholder geometry. Imported player models are normalized to a consistent approximate 2.15m height and grounded automatically.

Asset tools:
- Download the optional GLB files: `powershell -ExecutionPolicy Bypass -File .\\tools\\install_free_cricket_assets.ps1`
- Inspect GLB mesh, material, skin/rig, and embedded animation counts: `powershell -ExecutionPolicy Bypass -File .\\tools\\inspect_cricket_assets.ps1`
- The installer validates the GLB 2.0 file signature before keeping a download.

Current limitations:
- The downloaded character models were inspected and rejected: the reported rig/animation data is insufficient. A reusable runtime wrapper now validates imported humanoid scenes, but no realistic player model is integrated yet.
- Follow [docs/CHARACTER_ASSET_PIPELINE.md](docs/CHARACTER_ASSET_PIPELINE.md) to obtain, inspect, retarget, and preview a valid humanoid character.
- Real batting/bowling/run/fielding animation state machines, fielding AI, realistic ball physics, running between wickets, full innings/chase rules, broadcast camera cuts, crowd rendering, and mobile touch-specific controls remain to be built.
- The project currently uses Godot's Compatibility renderer, which is a conservative cross-platform starting point for Windows and Android. High-quality visual settings and performance profiles still need device testing.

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

Phase 1 is complete. Phase 2 participation logic and match-event preview have automated validation; local input/audio behavior still requires manual confirmation. Phase 3 has started with an early playable 3D batting-and-bowling delivery prototype. Full batting, bowling variations, fielding AI, polished player animations, complete match rules, fixtures, tournament administration, online multiplayer, and release builds remain pending.

## Disclaimer

This is an unofficial fan-made cricket game project. It is not affiliated with or endorsed by the IPL, BCCI, or any cricket franchise.
