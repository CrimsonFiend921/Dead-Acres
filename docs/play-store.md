# Putting Dead Acres on the Play Store

Rules checked on December 31, 2026:
[Android version](https://support.google.com/googleplay/android-developer/answer/11926878) (36, which the bundle has),
[size](https://support.google.com/googleplay/android-developer/answer/9859372) (500 MB, the bundle has about 300),
[testing](https://support.google.com/googleplay/android-developer/answer/14151465),
[pictures](https://support.google.com/googleplay/android-developer/answer/9866151),
[signing](https://support.google.com/googleplay/android-developer/answer/9842756),
[privacy policy](https://support.google.com/googleplay/android-developer/answer/10144311).

The package name `com.crimsonfiend.deadacres` can never change after the first upload.

## First release

1. **Merge** the open pull request into `main` with "Create a merge commit".
2. **Make the upload key, once.** On the repository's page: Code > Codespaces > Create
   codespace on main. In its terminal: `bash scripts/make_upload_key.sh`. It makes the key,
   asks for a sign-in with a short code, and stores the three secrets that the build needs.
   Download the key and its password from the folder KEY-TO-DOWNLOAD and save them in a safe
   place of your own, then delete the Codespace.
3. **Build the bundle:** Actions > play-store > Run workflow, on `main`. About 8 minutes
   later `play-store-bundle` is at the bottom of the run's page. It downloads as a zip, and
   the `.aab` inside is what Google takes.
4. **Publish the privacy policy:** Settings > Pages > Deploy from a branch, `main`, `/docs`.
   The page is then https://crimsonfiend921.github.io/Dead-Acres/privacy/
5. **Create the app** in [Play Console](https://play.google.com/console): Dead Acres, English
   (United States), game, free, package name `com.crimsonfiend.deadacres`. Leave Play App Signing on.
6. **Internal testing** first: upload the bundle and try it on your own phone. The test APK
   from GitHub is signed with another key, so uninstall it first. Its farm doesn't carry over.
7. **Fill in the store page and the forms** with the texts, pictures and answers below.
8. **Closed testing:** a personal account made after November 13, 2023 needs at least 12
   testers who stay signed up for 14 days in a row. Then "Apply for production" appears,
   which Google usually answers within 7 days.

## Every update after that

Players keep their farms: Google Play installs an update over the old version, and the game
reads saves from every earlier version (`tests/old_save.gd` checks that).

1. The change is merged into `main`, with a higher `version/code` in `export_presets.cfg`
   and a new `config/version` in `project.godot`. Google refuses a number it already had.
2. Actions > play-store > Run workflow, and download the bundle.
3. Play Console > the track (closed testing, or production) > Create new release > upload the
   bundle, write what is new (500 characters at most for each language), and roll it out.
   In production, start with 20% of players and raise it when nothing goes wrong. A rollout
   can be halted, but a version can't be taken back: a fix is a new version.
4. If an answer in the forms changed, for example because the game now sells something,
   change the form, `docs/privacy/index.html` and `scripts/privacy_panel.gd` first.

To keep saves working: never rename the save `user://farm.json` or an id that is in it (crops,
buildings, zombies, clothes), give everything new in the save a default, and raise
`SaveFile.VERSION` only together with code that reads the older one.

## Signing in with Google Play Games

The code is in `addons/play_games`, made to be copied into other games. Its README has the setup
in Play Console. The number of the project there is `play_games/project_id` in `project.godot`;
while it is `"0"`, the game offers no sign-in and `play-store.yml` refuses to build. Signing in works
only in builds from Google Play, because the other ones have another key. Achievements, leaderboards
and saves online don't exist yet, and would change the forms again.

## If the upload key is lost or leaked

The game is safe: Google holds the key that players' phones check, and this one only proves
who uploads. Run `bash scripts/make_upload_key.sh --reset`, then in Play Console, on the page
of Play app signing, choose "Request upload key reset" and upload the new
`upload_certificate.pem`.

## Answers for the forms

For the game as it is now. Google may word its questions differently.

| Form | Answer |
| --- | --- |
| Privacy policy | https://crimsonfiend921.github.io/Dead-Acres/privacy/ |
| Ads | No |
| Sign-in details | Everything is open without signing in |
| Target audience | 13 to 15, 16 to 17, 18 and over, see below |
| Data safety | Yes, it collects data, through Google's sign-in library. See below |
| Advertising ID | Not used |
| Government, financial, health, news | No to all |
| Category | Simulation |

**Data safety:** this is our reading of
[what Google says its Play Games library collects](https://developer.android.com/games/pgs/data-collection).
Collects or shares data: yes. Encrypted in transit: yes. Accounts: the game doesn't let players
create one, but they can sign in with one made elsewhere (Google Play Games). Deletion: yes, at
https://play.google.com/games/profile. Nothing is shared, and nothing is processed only for a moment.

| Data type | Required or optional | Purpose |
| --- | --- | --- |
| Personal info > User IDs | Optional | App functionality, account management |
| App activity > App interactions | Required | Analytics |
| App info and performance > Diagnostics | Required | Analytics |

**Target audience:** 13 and over, as the owner chose. The realistic demon, which was the reason,
is no longer in the studio's clip.
The cartoon pictures may still make Google say that the game
[appeals to children](https://support.google.com/googleplay/android-developer/answer/9867159).
Then either the pictures change, or children are included, which brings in the
[Families rules](https://support.google.com/googleplay/android-developer/answer/9893335).

**Age laws in some US states:** Texas, California, Alabama, Utah and Louisiana have passed laws
under which apps ask the store for a player's age range. The start dates differ, and courts are still
deciding on some. The game doesn't ask for it today. Decide before the public release, see
[Play Age Signals](https://developer.android.com/google/play/age-signals/v3/overview).

**Content rating:** choose the category for games. Then:

| Topic | Answer | Because |
| --- | --- | --- |
| Violence | Yes, cartoon | Zombies and guards hit each other with fists, forks and vegetables |
| Against people | Yes, human-looking guards | They turn red for a moment, fall over and fade away |
| Blood, gore, dying in pain | No | Nobody bleeds, and everyone comes back |
| Scary content | Mild | Friendly cartoon zombies, graves, pink brains, and demon and grim reaper costumes. If Google only offers yes or no: yes |
| Sex, nudity | No | The farmer can wear long johns |
| Bad language | No | |
| Alcohol, tobacco, drugs | No | |
| Gambling, or pretend gambling | No | |
| Players talk to each other or share content | No | Farm photos only leave through the phone's own share menu |
| Shares the player's location | No | |
| Digital purchases | No | Change this before the Store sells anything |

Fill in the questionnaire again whenever an update changes one of these answers.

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
> greenhouse, a windmill or a fountain with a skull in it. Buy land to push back the wild
> forest, collect decoration sets from a harvest corner to a creaky carnival, and watch
> your farm change with spring, summer, autumn and snow.
>
> GROW ZOMBIES
> Raise seven kinds, each with a job of its own: they plow, plant, water, feed and harvest
> for you. Bury one beside a crop, and it may climb out looking like that crop. There are 133
> of these mixes to find, and a marble statue for every kind you complete. Name them, train
> them and give them hats.
>
> INVADE THE NEIGHBORS
> Choose who goes first, combine zombies into teams, wake the ones who dream of brains and
> set off their special moves. Sometimes the neighbors strike back!
>
> ALWAYS SOMETHING TO DO
> A new event every week with a prize you can only win, three challenges a day, orders from
> the neighbors, holidays, seasons, trophies, and 100 levels to reach. From level 50 on you
> can prestige: begin again, with a badge and bonuses that stay for good.
>
> MADE FOR SHORT VISITS
> Crops never wither, zombies are never lost, and your farm waits for you. Play upright or
> on the side, in English or Spanish. No ads, no purchases, no internet needed.

**What's new:** The first version of Dead Acres. Tell us what you like and what gets in your way!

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
> invernadero, un molino o una fuente con una calavera. Compra terreno para hacer retroceder
> el bosque, colecciona conjuntos de adornos, desde un rincón de la cosecha hasta una feria
> chirriante, y mira cómo cambia tu granja en primavera, verano, otoño y con nieve.
>
> CRÍA ZOMBIS
> Hay siete tipos, cada uno con su propio trabajo: aran, plantan, riegan, abonan y cosechan
> por ti. Entierra uno junto a un cultivo y quizá salga con el aspecto de ese cultivo. Hay
> 133 mezclas por descubrir, y una estatua de mármol por cada tipo que completes. Ponles
> nombre, entrénalos y dales sombreros.
>
> INVADE A LOS VECINOS
> Elige quién va primero, forma equipos, despierta a los que sueñan con cerebros y usa sus
> golpes especiales. ¡A veces los vecinos contraatacan!
>
> SIEMPRE HAY ALGO QUE HACER
> Un evento nuevo cada semana con un premio que solo se puede ganar, tres retos al día,
> pedidos, fiestas, estaciones, trofeos y 100 niveles. Desde el nivel 50 puedes ganar
> prestigio: empiezas de nuevo, con una insignia y ventajas que se quedan para siempre.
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
| `screenshot-1` to `8` | 1080 x 1920 | For phones: the farm, an invasion, the seven zombies, a zombie's collection, autumn, night, winter, decorations in the shop |
| `tablet/tablet-1` to `6` | 1920 x 1080 | For 7 and 10 inch tablets |

Take new screenshots when the game looks different.

## Payments (later)

The Store shows the packs of brains and gold as coming soon, but no special looks (`scripts/paid_items.gd`).
Selling them needs, in this order: a payments profile and the products below in the
owner's Play Console, the Google Play Billing plugin in the game, prices that come from
Google, and a new answer for **Purchases** in the forms and the store text. Until then
`PaidItems.can_be_bought()` stays false, and nobody can pay for anything.

| Product | Price in the US | Holds |
|---|---|---|
| Jar, bucket, cart of brains | $0.99, $4.99, $9.99 | 30, 180, 400 brains |
| Pouch, pot, chest of gold | $0.99, $2.99, $4.99 | 150, 550, 1,100 of the player's best crop in gold, each once a day |
| Harvest all, Plant all, Water all | $1.99 each | One-tap button, bought once |
| Harvest, plant & water bundle | $4.79 | "Do the round", bought once |
| Four special looks | Not decided | |
