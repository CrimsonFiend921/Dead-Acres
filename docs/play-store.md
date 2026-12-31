# Putting Dead Acres on the Play Store

Rules checked on December 31, 2026:
[Android version](https://support.google.com/googleplay/android-developer/answer/11926878) (36, which the bundle has),
[size](https://support.google.com/googleplay/android-developer/answer/9859372) (500 MB, the bundle has about 212),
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
   Save the key and its password in a safe place of your own, then delete the Codespace.
3. **Build the bundle:** Actions > play-store > Run workflow, on `main`. About 8 minutes
   later `play-store-bundle` is at the bottom of the run's page. It downloads as a zip, and
   the `.aab` inside is what Google takes.
4. **Publish the privacy policy:** Settings > Pages > Deploy from a branch, `main`, `/docs`.
   The page is then https://crimsonfiend921.github.io/Dead-Acres/privacy/
5. **Create the app** in [Play Console](https://play.google.com/console): Dead Acres, English
   (United States), game, free. Leave Play App Signing on.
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
| Data safety | Collects nothing and shares nothing. [Google's rule](https://support.google.com/googleplay/android-developer/answer/10787469): what Google Play's billing takes from the player itself needs no mention, and the purchase number never leaves the phone |
| Advertising ID | Not used |
| Government, financial, health, news | No to all |
| Category | Simulation |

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
| Digital purchases | Yes | Packs of brains and gold, always with a known content, never by chance |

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
> forest, and watch your farm change with spring, summer, autumn and snow.
>
> GROW ZOMBIES
> Raise seven kinds, each with a job of its own: they plow, plant, water, feed and harvest
> for you. Bury one beside a crop and see how it changes. Name them, train them and give
> them hats.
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
> on the side, in English or Spanish. No ads, and no internet needed to play. A few packs of gold and brains can be bought, but
> nothing in the game needs them.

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
> el bosque y mira cómo cambia tu granja en primavera, verano, otoño y con nieve.
>
> CRÍA ZOMBIS
> Hay siete tipos, cada uno con su propio trabajo: aran, plantan, riegan, abonan y cosechan
> por ti. Entierra uno junto a un cultivo y mira cómo cambia. Ponles nombre, entrénalos y
> dales sombreros.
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
> en vertical o en horizontal, en español o en inglés. Sin anuncios y sin necesidad de
> internet para jugar. Se pueden comprar algunos paquetes de oro y cerebros, pero nada en el
> juego los necesita.

## Pictures in `store/`

| File | Size | Shows |
| --- | --- | --- |
| `icon.png` | 512 x 512 | The app icon |
| `feature_graphic.png` | 1024 x 500 | Jon's banner: the logo over the farm at sunset |
| `screenshot-1` to `8` | 1080 x 1920 | For phones: the farm, an invasion, the seven zombies, autumn, night, the Closet, winter, teams |
| `tablet/tablet-1` to `6` | 1920 x 1080 | For 7 and 10 inch tablets |

Take new screenshots when the game looks different.

## Payments

The Store sells packs of brains and gold through Google Play (`scripts/payments.gd`, with the
add-on in `addons/GodotGooglePlayBilling`). Rules checked on December 31, 2026.

**Before anything goes on sale:** Google shows the
[full address](https://support.google.com/googleplay/android-developer/answer/13628312) of
everyone who sells, and from March 1, 2027 a trader's
[phone number](https://support.google.com/googleplay/android-developer/answer/17594752) too. The
owner chose on December 31, 2026 to launch without sales because of this. Ask again first.

In this order:

1. **Privacy policy and forms:** merging this changes the policy's page. In Play Console, bring the
   content rating (digital purchases), the store texts and the trader declaration in line.
2. **Payments profile:** Play Console > Settings > Payments profile, with the bank account.
3. **Upload a bundle** with the billing permission to internal testing. Google only lets products
   be made after that.
4. **Make the products:** Monetize with Play > Products > One-time products > Create. Type the id
   exactly as below, because it can never change. One purchase option of the type Buy, multiple
   quantities off, then Activate. Don't name an amount for gold, since it depends on the farm.
5. **License testing:** in Play Console's settings for the whole account, add the email of every
   tester. **Testers who aren't on this list pay real money**, on test tracks too.
6. **Try it** on a phone with the game from Google Play: buy a pack, buy with the slow test card,
   close the game right after paying, and pay in flight mode.
7. Roll it out.

| Product id | Name | Price in the US | Holds |
|---|---|---|---|
| `brains_small` | Jar of brains | $0.99 | 30 brains |
| `brains_medium` | Bucket of brains | $4.99 | 180 brains |
| `brains_large` | Cart of brains | $9.99 | 400 brains |
| `gold_small` | Pouch of gold | $0.99 | 150 of the player's best crop in gold, once a day |
| `gold_medium` | Pot of gold | $2.99 | 550 of it, once a day |
| `gold_large` | Chest of gold | $4.99 | 1,100 of it, once a day |

The game shows Google's price in the player's own money, never the ones above. There is no
server, so no key or secret is needed. That also means that someone with a changed copy of the
game can cheat, but only on their own farm.

The debug build from GitHub never sells anything and says so. Not sold yet: the one-tap buttons
($1.99 each, $4.79 for all), the golden collar and the special looks.
