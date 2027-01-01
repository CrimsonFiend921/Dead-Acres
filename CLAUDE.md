# Dead Acres — Claude Code notes

## Project

**Dead Acres** is a zombie farming game for Android, built in Godot 4.7
(GDScript) and shipped through the cloud: Claude Code on the web edits this
repo, GitHub Actions builds a debug APK on every push to `main` and
publishes it to the `latest` GitHub Release. Nothing is installed locally.

## Stack decisions

- **Engine:** Godot 4.7.x, GDScript (not Mono/C#).
- **Target:** Android, upright and on its side, touch controls, Compatibility renderer.
- **Package:** `com.crimsonfiend.deadacres`, version code increments per
  release, version name semver.
- **CI:** GitHub Actions using the `barichello/godot-ci:4.7.2` Docker image.
  Debug-signed APK output to GitHub Releases.
- **Signing:** Debug keystore for the APK. `play-store.yml` builds the Play
  Store bundle by hand, signed with the owner's key from the repository's
  secrets, see `docs/play-store.md`. Never commit a key or a password.

## CI gates

Two gates must pass for a Release to publish:

1. **Build gate** — `godot --headless --export-debug "Android"` produces
   `build/game.apk` with a valid manifest (`aapt dump badging` shows a
   `package: name=` line).
2. **Startup gate** — `scripts/smoke_test.sh` runs `godot --headless
   --quit-after 120` and fails on `SCRIPT ERROR`, `ERROR: `, `USER ERROR`,
   or `leaked instance` markers in stderr. Do not rely on the engine exit
   code: Godot headless is known to return non-zero on clean shutdown.

   It then plays through every script in `tests/` with `scripts/run_tests.sh`.
   Add a check there for every new feature or fixed bug.

Run the smoke test locally before pushing when possible:
`bash scripts/smoke_test.sh`

## Art rules (important)

- All art, names, and zombie designs are **original**. This game is
  inspired by the farming loop of Zombie Farm (The Playforge, discontinued)
  but reuses nothing from it.
- Images in `references/` are **style reference only**. Never copy them,
  never use them as game assets, and never use the Zombie Farm Battles
  screenshot as art at all.
- Art style: bright, cheerful cartoon, chunky shapes, readable at phone
  size.

## Build order

1. Farm grid and planting (tappable plots, plot states)
2. Growth timers and save (real-time timers, JSON save, autosave on pause)
3. Shop and gold (seeds, fences, decorations)
4. Zombies and army (grave plots, army cap, zombie types)
5. Invasion mode (auto-battler against a neighbor farm)
6. Polish and release build (release keystore, AAB for the Play Store)

See `docs/game-design.md` for the full design: core loop, systems, v1
scope, and the crop/zombie tables to design.
