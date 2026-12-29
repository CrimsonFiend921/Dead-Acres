# Dead Acres

A cheerful zombie farming game for Android. Plow, plant, and harvest crops
for gold, plant corpses to grow an army of cute zombies, then send them to
invade the neighbors.

Inspired by the farming loop of Zombie Farm (The Playforge, discontinued),
with all-original art, names, and zombie designs. Nothing from the original
game is reused: no art, no names, no sounds.

## Play it

No local installs needed. Every push to `main` builds a debug APK in the
cloud with GitHub Actions and attaches it to the
[`latest` release](https://github.com/CrimsonFiend921/dead-acres/releases/tag/latest).

1. Open the `latest` release on your phone.
2. Download `game.apk`.
3. Accept the browser's "install unknown apps" prompt the first time, then
   **Install**.

## Build it (cloud route)

This project is built with Claude Code on the web
([claude.ai/code](https://claude.ai/code)) plus GitHub Actions. There is
nothing to install on your laptop: no Godot, no Android Studio, no JDK.

- Engine: Godot 4.7, GDScript, Compatibility renderer, upright and on its side.
- CI: `.github/workflows/android.yml` runs a headless Godot export inside
  the `barichello/godot-ci:4.7.2` image, runs the startup smoke test
  (`scripts/smoke_test.sh`), and publishes the APK to the `latest` release.
- The workflow runs on every push to `main`, on pull requests, on `v*`
  tags, and on manual dispatch.

Publishing on the Play Store is described in `docs/play-store.md`.

See `CLAUDE.md` for the project conventions Claude Code follows, and
`docs/game-design.md` for the game design.

## First prompt for Claude Code

Paste this into Claude Code on the web to start building:

> Build a Godot 4.x mobile game called Dead Acres, a zombie farming game
> inspired by the farming loop of Zombie Farm (plow, plant crops, grow
> zombies from corpses, invade neighbors) but with all original art, names,
> and zombie designs. Target Android APK, portrait, touch controls. Start
> with the project scaffold: Godot project, Android export preset (package
> com.crimsonfiend.deadacres), folder layout, a farm grid scene with
> tappable plots, and a debug APK export that runs on my phone. Use the
> mobile-development and export-pipeline skills.
>
> For art direction, use the images in the `references/` folder as style
> references only: the isometric farm grid, the zombie type lineup, and the
> night invasion battle. Generate original artwork inspired by their bright,
> cheerful cartoon style. Do not copy them, do not use them as game assets,
> and do not use the Zombie Farm Battles screenshot as art at all, it is only
> there for the general vibe of the original game.

Build order after the scaffold: farm grid and planting, growth timers and
save, shop and gold, zombies and army, invasion mode, polish and release
build.

## Project layout

- `scenes/` — Godot scenes (farm grid, invasion, menus)
- `scripts/` — GDScript, plus `smoke_test.sh` (CI startup gate) and
  `run_tests.sh`
- `tests/` — scripts that play the game by themselves and check it. Run
  `bash scripts/run_tests.sh`; the smoke test runs them too
- `assets/` — sprites and audio (original work only)
- `data/` — crop, zombie, and shop tables
- `docs/` — game design
- `references/` — style reference images only, never game assets
- `.github/workflows/` — CI: Android debug APK + release
