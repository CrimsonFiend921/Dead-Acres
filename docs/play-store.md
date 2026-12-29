# Putting Dead Acres on the Play Store

Everything on the game's side is ready. The steps below need the owner's own
account and key. Rules checked on December 28, 2026:
[Android version](https://support.google.com/googleplay/android-developer/answer/11926878),
[testing](https://support.google.com/googleplay/android-developer/answer/14151465),
[pictures](https://support.google.com/googleplay/android-developer/answer/9866151).

## 1. Decide before the first upload

- The package name `com.crimsonfiend.deadacres` can never change afterwards.
- Replace the stand-in art first, see `assets/standins/README.md`.
- The promo codes for testing are never in this bundle, see `docs/game-design.md`.

## 2. Make the upload key (once)

The key proves that updates come from you. Anyone who has it and its password
could pretend to be you, so it must never go into this repository.

On a computer with Java, or in a GitHub Codespace, run this and answer the
questions:

```
keytool -genkeypair -v -keystore upload.keystore -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

Keep `upload.keystore` and its password in two safe places, such as a password
manager and a backup drive. Then print it as text:

```
base64 -w0 upload.keystore
```

In the repository, open Settings > Secrets and variables > Actions, and add:

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | The text from the last command |
| `ANDROID_KEYSTORE_USER` | `upload` |
| `ANDROID_KEYSTORE_PASSWORD` | The password you chose. The key and the file must share it |

## 3. Build the bundle

After this work is on `main`: Actions > play-store > Run workflow. The finished
`dead-acres.aab` is in `play-store-bundle` at the bottom of the run's page.

Every upload needs a higher `version/code` in `export_presets.cfg` than the last.

## 4. Set up the store page

1. Create a [Play Console](https://play.google.com/console) account. Google
   charges a fee and checks your identity.
2. Create the app: Dead Acres, game, free. Leave Play App Signing on.
3. Copy the texts below and upload the pictures from `store/`.
4. Put `docs/privacy-policy.md` on a public web page and enter its link.
5. Answer the forms. For the game as it is now:
   - **Data safety:** collects and shares nothing.
   - **Ads:** none. **App access:** everything is open. **Purchases:** none.
   - **Content rating:** cartoon violence between zombies and guards, no blood.
     The game does have brains as a treat and graves, so mention them.
   - **Target audience:** your choice. Including children under 13 brings
     Google's extra rules for families.

## Payments (later)

The Store shows special looks, brains and gold as coming soon (`scripts/paid_items.gd`).
Selling them needs, in this order: a payments profile and the ten products in the
owner's Play Console, the Google Play Billing plugin in the game, prices that come from
Google, and a new answer for **Purchases** in the forms and the store text. Until then
`PaidItems.can_be_bought()` stays false, and nobody can pay for anything.

## 5. Test, then publish

A personal account made after November 13, 2023 first needs a closed test with at
least 12 people who stay signed up for 14 days in a row. After that, Play Console
offers "Apply for production", which Google usually answers within a week.

## Store texts

**App name:** Dead Acres

**Short description** (80 characters at most):

> Grow crops by day, raise zombies by night, and raid the farm next door!

**Full description:**

> Welcome to Dead Acres, the cheerful farm where the farmer is human and the
> vegetables look back at you.
>
> Plow, plant and harvest six silly crops. Bury a corpse, wait a little, and a
> new zombie climbs out to join your army. Then line them up and send them
> shambling into the neighbor's farm for gold and brains.
>
> - Build your own farm: every plot, fence and tree stands where you put it
> - Grow six zombies, from loyal Shambo to mighty Brutus, and discover their
>   mutations
> - Give zombies jobs, so they water, plant and harvest for you
> - Choose the marching order and wake zombies who dream of brains
> - Dress up your farmer, fill orders for the neighbors, and follow the farm
>   dog to buried treasure
>
> Crops never wither, zombies are never lost, and your farm waits for you.
> No ads, no purchases, no internet needed.

**What's new:** First release!

## Pictures in `store/`

| File | Size | Shows |
| --- | --- | --- |
| `icon.png` | 512 x 512 | The app icon |
| `feature_graphic.png` | 1024 x 500 | The logo over the farm from the intro screen |
| `screenshot-1` to `4` | 1080 x 1920 | The farm, ripe crops, an invasion, the Closet |

Take new screenshots when the stand-in art is replaced.
