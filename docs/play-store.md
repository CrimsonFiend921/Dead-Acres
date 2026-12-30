# Putting Dead Acres on the Play Store

Everything on the game's side is ready. The steps below need the owner's own
account and key. Rules checked on December 29, 2026:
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
5. Answer the forms with the next section.

### Answers for the forms

For the game as it is now. Google may word its questions differently.

| Form | Answer |
| --- | --- |
| Privacy policy | The link to your page |
| Data safety | Collects nothing and shares nothing |
| Ads | No |
| App access | Everything is open without signing in |
| Government, financial, health, news | No to all |
| Target audience | Suggested: 9 to 12 and every older group, see below |

**Target audience:** Google may refuse an app for older players only when its pictures
appeal to children, and cartoon zombies do. Including children brings in the
[Families rules](https://support.google.com/googleplay/android-developer/answer/9893335).
The game has no ads and collects nothing, which keeps those short. Read them again before
selling anything for real money.

**Content rating:** choose the category for games. Then:

| Topic | Answer | Because |
| --- | --- | --- |
| Violence | Yes, cartoon | Zombies and guards hit each other with fists, forks and vegetables |
| Against people | Yes, human-looking guards | They turn red for a moment, fall over and fade away |
| Blood, gore, dying in pain | No | Nobody bleeds, and everyone comes back |
| Scary content | Mild | Friendly zombies, graves, and pink cartoon brains as treats |
| Sex, nudity | No | The farmer can wear long johns |
| Bad language | No | |
| Alcohol, tobacco, drugs | No | |
| Gambling, or pretend gambling | No | |
| Players talk to each other or share content | No | Farm photos only leave through the phone's own share menu |
| Shares the player's location | No | |
| Digital purchases | No | Change this before the Store sells anything |

Fill in the questionnaire again whenever an update changes one of these answers.

## Payments (later)

The Store shows special looks, brains and gold as coming soon (`scripts/paid_items.gd`).
Selling them needs, in this order: a payments profile and the products below in the
owner's Play Console, the Google Play Billing plugin in the game, prices that come from
Google, and a new answer for **Purchases** in the forms and the store text. Until then
`PaidItems.can_be_bought()` stays false, and nobody can pay for anything.

| Product | Price in the US | Holds |
|---|---|---|
| Jar, bucket, cart of brains | $0.99, $4.99, $9.99 | 30, 180, 400 brains |
| Pouch, pot, chest of gold | $0.99, $2.99, $4.99 | 150, 550, 1,100 of the player's best crop in gold, each once a day |
| Harvest, plant, water button | $1.99 each | One-tap button, bought once |
| All three buttons | $4.79 | "Do the round", bought once |
| Four special looks | Not decided | |

## 5. Test, then publish

A personal account made after November 13, 2023 first needs a closed test with at
least 12 people who stay signed up for 14 days in a row. After that, Play Console
offers "Apply for production", which Google usually answers within a week.

## Store texts

**App name:** Dead Acres

**Short description** (80 characters at most):

> Grow crops by day, raise zombies by night, and raid the farm next door!

**Full description** (4,000 characters at most):

> Welcome to Dead Acres, the cheerful farm where the farmer is human and the
> vegetables look back at you.
>
> Plow, plant and harvest. Bury a corpse, wait a little, and a new zombie climbs out to
> join your army. Then line them up and send them shambling into the neighbor's farm for
> gold and brains.
>
> BUILD YOUR OWN FARM
> Every plot, fence, tree and building stands where you put it. Add a kitchen, a
> greenhouse, a windmill or a fountain with a skull in it.
>
> GROW ZOMBIES
> Raise eleven kinds, from loyal Shambo to Beamer the sunflower. Bury one beside a crop
> and see how it changes. Name them, train them, give them hats, and let them water, plant
> and harvest for you.
>
> INVADE THE NEIGHBORS
> Choose who goes first, combine zombies into teams, wake the ones who dream of brains and
> set off their special moves. Sometimes the neighbors strike back!
>
> ALWAYS SOMETHING TO DO
> A new event every week with a prize you can only win, three challenges a day, orders from
> the neighbors, holidays, seasons, trophies, and 100 levels to reach.
>
> MADE FOR SHORT VISITS
> Crops never wither, zombies are never lost, and your farm waits for you. Play upright or
> on the side, in English or Spanish. No ads, no purchases, no internet needed.

**What's new:** First release!

**Spanish short description:**

> ¡Cultiva de día, cría zombis de noche y asalta la granja de al lado!

**Spanish full description** (have a native speaker read it first):

> Te damos la bienvenida a Dead Acres, la granja alegre donde quien cultiva es humano y
> las verduras te devuelven la mirada.
>
> Ara, planta y cosecha. Entierra un cadáver, espera un poco y un nuevo zombi saldrá para
> unirse a tu ejército. Después, ponlos en fila y mándalos a la granja del vecino a por oro
> y cerebros.
>
> CONSTRUYE TU GRANJA
> Cada parcela, valla, árbol y edificio está donde tú lo pones. Añade una cocina, un
> invernadero, un molino o una fuente con una calavera.
>
> CRÍA ZOMBIS
> Hay once tipos, desde el fiel Shambo hasta Beamer, el girasol. Entierra uno junto a un
> cultivo y mira cómo cambia. Ponles nombre, entrénalos, dales sombreros y deja que rieguen,
> planten y cosechen por ti.
>
> INVADE A LOS VECINOS
> Elige quién va primero, forma equipos, despierta a los que sueñan con cerebros y usa sus
> golpes especiales. ¡A veces los vecinos contraatacan!
>
> SIEMPRE HAY ALGO QUE HACER
> Un evento nuevo cada semana con un premio que solo se puede ganar, tres retos al día,
> pedidos, fiestas, estaciones, trofeos y 100 niveles.
>
> PARA PARTIDAS CORTAS
> Los cultivos nunca se marchitan, los zombis nunca se pierden y tu granja te espera. Juega
> en vertical o en horizontal, en español o en inglés. Sin anuncios, sin compras y sin
> internet.

## Pictures in `store/`

| File | Size | Shows |
| --- | --- | --- |
| `icon.png` | 512 x 512 | The app icon |
| `feature_graphic.png` | 1024 x 500 | Jon's banner: the logo over the farm at sunset |
| `screenshot-1` to `6` | 1080 x 1920 | The farm, ripe crops, an invasion, teams, the menu, the farm at night |

Take new screenshots when the stand-in art is replaced.
