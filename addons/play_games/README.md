# Play Games sign-in

Signs the player in with Google Play Games. Nothing in this folder belongs to one game, so it
can be copied into any Godot 4.7 game for Android that uses the Gradle build.

## Put it into another game

1. Copy this folder to `addons/play_games/`.
2. In `project.godot`:

   ```
   [autoload]
   PlayGames="*res://addons/play_games/play_games.gd"

   [editor_plugins]
   enabled=PackedStringArray("res://addons/play_games/plugin.cfg")

   [play_games]
   project_id="0"
   ```

   If the game already has these sections, add the line or the plugin to them. With `"0"` the
   game builds and runs, but nobody can sign in.
3. In `export_presets.cfg`, `exclude_filter` must not leave out `play_games.gd`. So name
   `addons/play_games/plugin.gd` there rather than all of `addons/*`.
4. Set up the game in Play Console, see below, and put its Project ID into `project_id`. It isn't secret.
5. Show it in the game: `PlayGames.is_available()`, `is_signed_in`, `player_name`, `sign_in()`
   and the signals `changed` and `answered`. Offer `sign_in()` once at a calm moment early on,
   such as after the tutorial, and again in the settings.
6. Update the privacy policy and Play Console's data safety form, see `docs/play-store.md` in
   Dead Acres for the answers.

There is no signing out in the game: Google leaves that to the Play Games app.

## Play Console, once per game

Under **Grow users > Play Games Services > Setup and management**:

1. **Configuration:** create a project for the game and note its Project ID.
2. **Credentials > Configure:** the consent screen in Google Cloud, for external users, published.
3. **Add credential > Android:** an OAuth client with the game's package name and the SHA-1 of the
   **app signing key** (Test and release > Setup > App signing). With the SHA-1 of another key,
   signing in fails. A build that isn't from Google Play needs a second client with its own SHA-1.
4. **Testers:** your own account, and the test tracks under Release tracks.
5. **Publishing:** when it works, and at least two hours before the game is released.

Google's pages: [setup](https://developer.android.com/games/pgs/console/setup),
[sign-in](https://developer.android.com/games/pgs/android/android-signin),
[data](https://developer.android.com/games/pgs/data-collection).
