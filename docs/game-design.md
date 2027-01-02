# Dead Acres — Game Design

**One-line pitch:** A cheerful farming sim where you plow, plant, and
harvest crops for gold, and plant corpses to grow an army of cute zombies,
then send them to invade the neighbors.

**IP note:** Inspired by the farming loop of Zombie Farm (The Playforge,
discontinued). All art, names, and zombie designs in Dead Acres are
original. Nothing from the original game is reused.

## Core loop

1. Plow plots, plant crops (carrots, pumpkins, corn). They grow in real
   time. Harvest for gold.
2. Plant corpses in special grave plots. Zombies grow over a longer timer.
   Harvest them into your army (cap it, e.g. 16).
3. Spend gold in the shop on seeds, fences, decorations, and new plot types.
4. Once you have enough zombies (e.g. 8+), invade a neighbor farm. Zombies
   shamble in one by one, the neighbor's guards fight back with
   pitchforks. Win and you loot gold and brains.
5. Level up to unlock new crops, zombie types, and decorations. Daily
   bonuses keep players coming back.

## Systems

- **Top of the farm screen:** level and XP progress, energy, and gold. Energy is
  the zombies' stamina: invasions use it up, and one point of 100 comes back
  every 90 seconds, also while the app is closed. Farming never costs energy.
- **Farm screen:** besides the bars at the top, only the Store, the pencil under it that
  edits the farm, in the same size, the season clock (as large, so it can be read), the weather while there is some, the seed in use (bottom left, opens the
  seeds) and the three planks (bottom right). The planks open a menu with everything
  else: Seeds, Building, Tools, Zombies, Invasion, Closet (the farmer's outfits),
  Zompedia, Goals, High Score, Settings and Home. Most of them open a menu that slides
  up from the bottom. While the player places or removes something, Cancel and a
  confirm button take the buttons' place.
- **Barn style:** every menu is the front of an old barn from Jon's art, with a crow, a
  roof, the title on a hanging sign, a round Close button and a few things of its own
  (`Stall.THINGS`, `Stall.ORNAMENTS`). Windows are barn doors with the title on a sign
  (`Dialog.SIGNS`), and victory, defeat, a new level and the present have signs of their
  own. All pieces are in `assets/sprites/stall/` (`scripts/stall.gd`,
  `scripts/hud_style.gd`). Orange cards are for sale, green ones owned, gray ones locked
  and the golden one is chosen. On a phone on its side the tabs stand to the left of the
  cards. Decorations never cover a text or a button.
- **Farm grid:** the farm is open grass on one isometric tile grid, and
  everything standing on it was placed by the player. The grid only shows while
  something is being placed or edited. A tap on empty grass does nothing. Plots
  come from the Building menu: after choosing Plot there, every tap on a free spot puts
  one down, until the player taps Done. They are free. Plots have states
  (empty, plowed, planted, growing, ready) and stay in place after harvest.
  Anything placed can be deleted again.
- **Art:** Jon's sheets from 2026-12-29 are drawn at almost twice the size the game was
  laid out for, so `Sprites.SHARP` scales them down and they stay sharp on a phone.
  The farmer is a person, a man or a woman. So are the neighbors' guards and
  bosses, in clothes of their own. The army are zombies.
- **Farmer:** every farm asks once who runs it, the man or the woman, and Settings
  can switch any time. Both have long johns on under their clothes. The
  Closet's clothes are layers over them, made by `art/farmer-bases-hats/people.py`
  in the project's files, and a hat has a part in front of the head and one behind.
- **One plot at a time:** taps and swipes line up plots, which get a white edge. The
  farmer walks to one after the other and plows, plants or harvests it, about a second
  each. The line waits while the player edits or fights (`scripts/chores.gd`).
- **A seed in the hand:** crops are planted only while the player holds a seed. A tap on a
  plowed plot opens the seeds, and picking one plants that plot and keeps the seed in the
  hand: its bag is green and Done stands beside it. Then taps and swipes plant, until Done,
  the back button, the last seed or another mode. Without a seed, a drag over plowed plots
  moves the view. A tap on a plot that waits for the farmer never adds another job. Plant
  all and the helpers don't need a seed in the hand.
- **Strolling:** with nothing to do the farmer rests 4 to 9 seconds, then walks
  slowly to another spot on the farm. Any job, edit or fight ends the walk.
- **Buying:** one tap never spends gold or brains. In the shop, the Store, the Closet
  and the Zombies menu a tap chooses a card, and the Buy button below names it and its
  price (`scripts/buy_bar.gd`). Clothes are tried on by the farmer above the menu
  first. Buttons elsewhere that spend something say what and how much.
- **Seeds run out:** planting uses up a seed of the chosen kind. After the last one
  nothing can be planted until the player switches to another kind or buys more.
  Carrot seeds never run out. Every crop sells for more than its seed costs and gives XP.
- **Swiping:** a drag that starts on a plot with work to do lines up
  every plot it crosses. The first plot decides the job, and plots in
  another state are left alone. Planting stops when the chosen seed runs out. A
  drag that starts anywhere else, or with two fingers, moves the view.
- **Plot signs:** growing crops show the time left and a progress bar, and ripe
  crops carry a bobbing badge. Signs are drawn above everything on the farm.
- **Editing:** the pencil under the Store starts it. A tap or drag picks up a plot
  (with its crop), the barn (with what it stores) or anything else placed. It can
  then be put down elsewhere, rotated (mirrored, because everything is drawn from
  one side; not for plots) or deleted, all for free. Deleting asks first only if
  something would be lost, and buildings go back to the Building menu.
- **Tools:** Dig up takes an unripe crop out, keeps the plot plowed, and gives the
  seed back, so a wrong seed costs only time.
- **Barn:** the player places one beginner barn (2 x 2 tiles) for free. It stores
  up to 100 harvested crops, and tapping it sells them for gold: one at a time,
  all of one kind, or everything. With an order board on the farm, selling
  everything keeps what the open orders ask for. Ripe crops wait on their plot until there is a
  barn with room. Gold upgrades it to the Big barn (200 crops, 400 gold), the
  Grand barn (400 crops, 1500 gold) and, from level 26, the Monster barn (800
  crops, 10000 gold). Upgrades also raise the army cap from 8 to 12, 16 and 20, and survive removing the barn.
- **Placement bonuses:** what stands beside a plot matters, and only what the
  player placed counts. Two plots with the same crop side by side each pay 10%
  extra gold when harvested, and get a golden outline. Tiles that would help
  light up before something is placed.
- **Useful buildings:** a well makes crops planted on the 8 tiles around it grow
  25% faster. A scarecrow adds 20% gold to harvests around it. Each silo adds
  room for 50 crops to the barn.
- **Order board:** once placed, it holds three orders for a mix of the player's five best crops, paying
  1.5 times their price and half their XP again. Orders never run out of time,
  can be swapped for free, and a new one comes an hour after each is filled.
- **Order of the day:** from level 8 the order board also has one large order every day, until
  midnight, for five kinds of crops at once. It asks for about 60% of what the plots hold, but
  never more than half of the barn, and pays three times the price of the crops and 2 brains.
- **Shop:** a free building that every farm gets one of. A tap on it sells seeds in packs of 5 (1, 5 or 10 packs at a time, or up to 100 on a farm larger than 10 x 10), houses, fences, plants and
  decorations. Seeds go to the Seeds menu and things to place go to the Building
  menu. The tutorial has new players put it up after their first sale, and whatever leads
  to the shop starts with placing it if it isn't there. It can be moved, not deleted.
- **Store:** the icon at the top right and the button on the intro screen. It sells
  boosters for half an hour (`scripts/boosters.gd`): double XP and crops that sell for
  50% more cost 3 brains each, full energy 2 brains, crops that grow twice as fast 100
  gold and a farmer who is twice as quick 60 gold for each of the player's levels. More
  of one kind add up to 2 hours. Signs under the icon show the time left.
  A second one of a kind on the same day costs twice as many brains, and every one after
  that four times as many, so a day can't be bought. Boosters for gold keep their price.
- **Shortcuts:** a tab in the Store with one-tap buttons for the farm (`scripts/shortcuts.gd`,
  `scripts/field_buttons.gd`, `scripts/field_rounds.gd`). Harvest, plant and water cost 500
  brains each from levels 10, 28 and 16, or 1,200 for all three, which is 20% less. They are
  bought once and stay on a new farm. Google Play will sell them too, for $1.99 each or
  $4.79 together, once there are payments. Who has all three gets one button, "Do the round",
  that harvests, plants and waters. The cards in Tools do the same for free.
- **What's waiting:** a green number at the top left counts what waits for the player, and
  opens a list where every line leads to its place (`scripts/waiting.gd`).
- **Real money:** packs of brains and gold have their tabs in the Store (`scripts/paid_items.gd`). While
  `PaidItems.can_be_bought()` is false, every card and the board say that they come soon, and nothing can be
  bought. Special looks are planned and don't show yet. A tap on the gold or the brains at the top opens their
  packs, and a tap on the energy opens the boosters.
  Brains: 30 for $0.99, 180 for $4.99, 400 for $9.99. Gold: as much as 150 of the player's best
  crop for $0.99, 550 for $2.99 and 1,100 for $4.99, each once a day, so it is worth about the
  same at every level. A pack saves days, not months: levels are never for sale, and 500 brains
  cost far more in packs than the $1.99 one-tap button.
  Boosters never cost real money, and everything that helps can be earned by playing.
- **Building:** the Building menu holds everything the player can place. Plots,
  the barn and the shop are free, and the rest has to be bought first: a card the player
  owns none of leads to the shop. Something removed from the farm goes back to
  Building, so nothing bought is lost. Houses, the shop, the kitchen, the windmill and the silo
  take 2 x 2 tiles. A well, an order board and a grave take one.
  Everything but plots and the barn can be flipped.
- **What it does, before buying:** the line above the Buy button in the shop says
  what the chosen thing does, with the game's own numbers, or that it is only a
  decoration (`Structure.about()`, `ShopPicker.about()`). Seeds show their time
  and price. `tests/buying.gd` compares the texts with the numbers in the scripts.
- **Walking around things:** zombies, farmer and dog find ways around buildings,
  fences, decorations and plots (`scripts/paths.gd`). Gates open for everyone.
  Fences keep strolling zombies in or out, so a fence with a gate makes a pen. Someone with a
  job may cross plots and jump a straight fence when there is no other way, and
  where walls leave no way at all, dives into the ground and comes up at the job.
  So no job ever gets stuck.
- **Farm expansion:** the farm starts at 5 x 5 tiles. Land is bought in the Upgrade
  menu behind the planks (`scripts/upgrade_picker.gd`, `scripts/land.gd`), one step after
  the other. Up to 10 x 10 a step adds one column and one row, from there on two of each, up to 32 x 32
  at level 100. Every step past 10 x 10 also gives the barn room for 50 more crops.
- **Forest:** all land the player doesn't own is wild forest (`scripts/forest.gd`), with a
  picture of its own in autumn and in winter. Buying land clears that part of it. Nobody can tap it,
  farmer, zombies and pets stay out of it, and only somebody placing a thing there is told to buy land.
- **Large farms:** past 12 x 12 the view shows a part of the farm, starting at the barn, and
  the player drags or zooms out to the whole of it. The Building menu gets a Field, 4 x 4 plots at once.
  The farmer hurries when the line is long: twice as fast with 40 more jobs, up to 12 times, so a full
  32 x 32 is harvested in about two minutes. `tests/large_farm.gd` plays through all of it.
- **Never stuck:** carrot seeds, plots and the barn are free, and removing things
  is free, so a player with no gold can always grow and sell carrots.
- **Real-time growth timers** that keep ticking while the app is closed
  (save timestamps, compute on load). They run from half a minute to eight hours.
- **Looking around:** one finger drags the view, two fingers move and zoom it. The game opens close
  to the farmer (`FarmView.OPENING`), and placing things keeps the view as close as it is.
  Everything keeps its size on the screen however much land there is, and the backdrop
  never stretches. A 32 x 32 farm fills it from side to side, and nobody can look past its edge. Home in the plank menu leads back to the intro screen.
- **Two currencies:** gold (earned) and brains (premium, earned from
  invasions and daily rewards).
  Every new level also gives a brain, and every fifth level gives three. A brain finishes a grave or wakes a
  knocked out zombie at once.
- **Weather:** changes every two hours at most and follows from the time alone
  (`scripts/weather.gd`). Rain, and snow in winter, waters every growing crop once
  (10% sooner). Fog lets zombies rise 15% sooner. A sign at the top says so.
- **Languages:** English and Spanish, chosen in Settings, starting with the phone's
  language. The scripts stay in English and `scripts/phrases.gd` translates what the
  labels show, with the phrases in `assets/languages/es.json`. A new text needs a
  line there. `LANGUAGE_TO_TEST=es bash scripts/run_tests.sh` lists missing ones.
  Titles that are part of the art (menu icons, intro buttons) stay in English.
- **Reminders:** off until the player turns them on in Settings. When the game goes to
  the background, it plans up to four notifications: all crops ripe, first zombie,
  first dish, energy full. Nothing within 5 minutes, and nothing between 10 pm and
  8 am. (`scripts/reminders.gd`, Android part in `addons/reminders/`)
- **Learning the game:** the hand leads a new player from the barn to the first invasion
  (`scripts/farm_lessons.gd`). While the first crop grows, a tour points at everything on the
  screen, one short note each (`Guide.TOUR`). A new level that brings a building, a pet or
  a tool is followed by a tip that points at where it is (`opened_…` in `Guide.TIPS`). A switch in
  Settings turns all of it off, and turning it on again skips everything that was missed, so only new things
  bring a tip. Settings also has a page on how to play (`scripts/how_to_panel.gd`), where a button on every
  topic opens its numbered steps (`scripts/how_to_steps.gd`). A new feature needs its steps there.
- **Season clock:** each season lasts a week, from Monday to Sunday by the phone's clock, so
  a year on the farm takes four weeks. It follows from the date alone and is the same for
  everyone. The round clock at the top has a quarter for each season and a hand that goes
  around (`scripts/season_dial.gd`). A tap opens a window with the season now, the days left,
  and what each season does; a tap on another quarter shows that one
  (`scripts/season_panel.gd`). The same window opens by itself once for every season that
  begins, or when the player is back; after a longer break only for the season now. It waits
  for the tour, battles and open menus. Holidays keep their real dates.
- **Crops in and out of season:** every other crop also has the season it grows in for real
  (`Seasons.OF_CROP`; brain berries are made up and fill the winter). Planted in its season
  it needs 25% less time. In the season farthest from its own, across the clock, it sells for
  20% more (summer crops in winter, spring crops in autumn, and the other way round). In the
  two seasons between there is no bonus. Nothing is ever slower or cheaper than its usual
  numbers. A round sign on the seed cards shows the season, with a stopwatch while it grows
  faster or a green +20% tag while it sells for more.
  Checked against the economy by calculation, with the best crop for one plot at every
  level, and a visit every ten minutes to once a day: selling right away brings about 7% more
  profit on average over the year (6 to 12%, and up to 24% with every crop and a few visits a
  day), down from about 20% when three seasons paid more. Keeping everything for the
  peak season still brings 25 to 30%, limited by the room in the barn, so waiting is now worth
  it. Orders (1.5 times the price), the daily order and dishes still pay more, and all rewards
  go by the usual prices.
- **Grass of each season:** `grass_day_winter.webp` and `grass_night_winter.webp` in
  `assets/backdrops/` replace the usual grass in winter as soon as both are there, and the
  same goes for the other seasons (`scripts/ground.gd`).
- **Snow on things:** in winter snow lies on every building and decoration on the farm, not
  on characters and crops, and not in the menus. Each has a picture of only its snow in
  `assets/sprites/snow/`, with the same name, laid over the usual one
  (`scripts/snow_cover.gd`). It is 16 pixels larger to the top and both sides. A new building
  or decoration needs one too; `tests/snow_cover.gd` lists those without.
- **Seasons:** each has a crop that the shop sells only then: strawberry (spring),
  melon (summer), grapes (autumn), frost cabbage (winter). All open at level 4, take 20
  minutes, cost 30 gold for 5, sell for 24 and give 9 XP. (`scripts/seasons.gd`)
- **Holidays:** Zombie Hearts Week (Feb 7 to 16), the Great Egg Hunt (Mar 20 to Apr 25),
  the Midsummer Moon (Jun 15 to Jul 10), Fright Night (Oct 15 to Nov 3) and the
  Frosty Feast (Dec 10 to Jan 6). Each sells one hat and one decoration, which the
  player keeps. (`scripts/holidays.gd`)
- **Tips for new levels:** `scripts/news.gd` writes them from the numbers in the game: what it does,
  where it is and what it costs. Crops and pure decorations have none; the level window shows them.
- **Hats for zombies:** any hat bought in the Closet, chosen on the zombie's own panel
  (`scripts/zombie_hat.gd`). It is only for looks.
- **Greenhouse:** from level 12, for 800 gold. It covers 2 x 2 tiles and grows the crops
  of all four seasons, whatever the date is: 5 of one kind at a time, in 30 minutes.
  It uses the player's own seeds, or else buys a pack. A brain finishes it right away.
  What a full barn has no room for waits inside (`scripts/greenhouse.gd`).
- **Kitchen:** from level 8. It takes crops from the barn and cooks one dish at a
  time, from carrot juice in 2 minutes to ghost curry in eight hours. A windmill
  on the farm makes every dish 25% faster. A tap on the finished
  dish sells it for about twice what its crops are worth, with the XP for harvesting them again. A brain
  finishes it right away. Recipes are in `scripts/recipes.gd`.
- **Graves:** bought and placed like other buildings. Tapping an empty one opens
  the Zombies menu to buy a corpse for it. When the zombie has risen, a tap
  adds it to the army, if the barn's army cap allows.
- **Night shift:** graves get 25% more done between 6pm and 5am, also while the
  app is closed.
- **Mutations:** a crop growing right beside a grave when the corpse is buried
  has a 1 in 5 chance to change the zombie. The first one, which the walk-through
  leads to, always works. The Bury tab says which crop is there. Each crop has its own mutation. A
  ripe grave then shows a clawing hand of that crop (`sprites/graves/`), the same for every kind, and
  after the tap the zombie climbs out in its two rising poses. Every pair of
  zombie and crop has nine pictures of its own (`sprites/zombies/mixed/`, `Sprites.mixed()`), on the
  farm, in battle and in every menu. Only hats from the Closet go on top.
  Lists of zombies show a plaque instead (`<crop>_plaque.webp`, `Zombie.portrait()`): its head on a
  shield with the name of its kind, like the plain ones have.
- **Room for zombies:** the barn and the hotel set how many zombies there can be, and the land
  how many of each kind (`ZombieTypes.ROOM`): 4 Shambos but 1 Brutus at the start, more with each
  step of land. The cards show "3 of 4". Zombies over the limit from older saves stay.
- **Army:** the zombies stroll around the farm. The Zombies menu shows them all,
  and a tap on one feeds it, gives it a job, or lets it go.
- **Farm jobs:** a helper works by itself while the app is open, one plot every
  12 seconds or so. Off duty is the default.
- **Feeding:** one stored crop per zombie boosts it in its next invasion.
- **Locked things are secret** (`scripts/secret.gd`): what the level hasn't opened yet is only a
  dark shape in a chained box, in every menu and list. It has no name, level, price or text, and a
  tap does nothing. Goals, trophies, tips and How to play leave it out as well: a sentence about it
  goes in `Secret.SENTENCES`, and a topic gets its unlock in `HowToPanel.PARTS`. Still shown: what
  costs too much, the "Soon" bundles, the roadmap, and the level of the next Farmhand.
- **Zompedia:** every zombie and mutation, as dark shapes until grown. The Plants tab has all crops,
  and a tap on one shows what it needs and what it gives (`scripts/plant_panel.gd`).
- **Invasion mode:** an auto-battler. Three to eight zombies walk in one by one,
  in the marching order the player sets by dragging portraits, and cost 5 energy
  each. Guards fight back with pitchforks, and every third one throws
  tomatoes. A distracted zombie stops for 6 seconds, unless a tap wakes it, which
  also makes it angry: 60% faster for 3 seconds. The side with someone left
  standing wins. The player can retreat at any time.
  A 2x button speeds the battle up, and afterwards a page shows what every zombie
  did.
- **Neighbors:** three farms to invade. Three wins on one open the next, and the
  second and third end with a boss, whose hits splash.
- **Stars:** a zombie earns stars after 1, 3, 6, 10 and 15 invasions won, also
  when it was knocked out in one. Each star adds 8% health and damage.
- **Sentry fence:** a 2 x 2 pen with lanterns, from level 26. Every 8 hours a nosy
  neighbor runs from it and drops as much gold as 8 of the player's best crop are worth, and
  every fifth one a brain too. A coin over the fence shows it, and a tap collects it.
  A visitor runs from one fence only, so more of them bring nothing extra.
  A farm without one loses nothing (`scripts/sentry_fence.gd`).
- **Wheelbarrow:** from level 22. While it stands on the farm, every fifth crop
  harvested from a plot brings one more, if the barn has room.
- **Training:** from level 14 a zombie can be trained with gold, up to 10 times. Each
  training adds 5% health and damage for good. The first costs 400 gold and every next
  one 1.4 times as much, about 27,000 gold for all ten. From level 30 on, every tenth
  level allows two more, up to 26 at level 100. Most players will have
  gold left over by then, and this is where it goes. The last growth steps
  of Bristle's farm are meant for trained zombies with stars.
- **Special moves:** after 9 seconds of fighting a bolt floats over a zombie, and
  a tap uses its move: Shambo makes everyone angry, Drizzle splashes everyone close
  by, Pip throws at four guards, Sprig heals everyone, Mort puts guards close by to sleep for 3 seconds, Brutus
  hurts everyone close by and throws them back, and the farmhand stabs everyone in
  front.
- **Harvesting:** a tap anywhere on a crop counts, also on its face or its ripe
  badge. Without a barn, a tap on a ripe crop offers the free barn and stores the
  crop once it stands. The time left only shows for 4 seconds after a tap.
- **Goals:** twelve goals with two to four steps each, such as harvesting 100
  pumpkins or winning with only Shambos, pay gold and brains. The Goals page
  collects them, and a green number on its icon shows how many wait.
- **Collect all:** once several rewards wait on the Goals pages, one button collects them.
- **Seeds:** the Seeds menu lists crops in the order they open up, with how long each grows and
  what one seed earns after its price.
- **Saved lines:** the Invasion menu keeps three lines of zombies to come back to.
- **Names:** the player can give each zombie a name of up to 12 letters.
- **Knocked out, not lost:** beaten zombies regrow in a quarter of their normal
  time, without needing a grave.
- **Day/night cycle:** the farm follows the clock of the phone. Jon's day grassland
  shows by day and Jon's night grassland at night. One fades into the other from
  6 to 7:30 pm and from 3:30 to 5 am, and the light goes from a pink dawn over a
  clear noon to a golden evening and a red dusk (`scripts/daylight.gd`). In winter dawn, evening and
  dusk are cool and blue instead. Invasions
  have the same light. Fireflies only come out in the dark. Signs stay bright.
- **Save system:** local save file (JSON) with one backup, written shortly
  after every change and again on pause/quit.
- **Closet:** hats, shirts, overalls and tools for the farmer, bought with gold
  or brains. Clothes only change the looks. The straw hat, cream shirt, denim
  overalls and iron hoe are free.
- **Daily present:** one for every day the player visits: gold, corn seeds, twice the
  gold, tomato seeds, a brain, pumpkin seeds, 3 brains, and then over again. The gold is
  worth 5 of the player's best crop, 30 at first, and the seeds get better with the levels.
  Missing a day loses nothing.
- **Crop hats:** planting a crop for the first time wins its hat for the farmer, 16 in all. Nobody
  sells them, and zombies can't borrow them. Farms from before get the hats of what they have grown.
- **Pet houses:** a pet moves in when its house is bought (300 gold, level 6) and placed. It roams
  the farm and naps at home. The house changes at training level 5 and 10 (`Pets.HOUSE_LEVELS`).
  Tapping the pet or its house opens the training, and the on/off switch for fighting in invasions.
  In battle its name stands under it. Farms that had a pet get its house as a gift.
- **Pets in invasions:** one pet comes along, or the dog and the cat together with the double
  collar (100 brains once, later also $0.99 with Google Play). Nobody hits a pet: it fights for
  16 seconds and then naps for 6. The dog gives all zombies 5% more health and bites for 18%
  of a zombie's usual hit. The cat hisses every 6 seconds, and guards near it hit 10% weaker for
  5 seconds; it scratches for 10%. Training has 10 levels. The first costs 400 gold and each one
  after it twice as much, and adds 1% health (dog) or 1.5% weaker hits (cat). In simulated battles
  one pet is worth about 3 to 4 wins further at Captain Brack's swamp, and both about 6.
- **Breeds and coats:** only a look, chosen in the Closet. Usual ones cost gold (600 to 1,500),
  special ones 15 to 20 brains, never real money. A look without pictures isn't shown. New ones
  need pictures from `cut.py` in the art folder and a line in `scripts/stature.gd`.
- **Jay:** a dog for 500 brains or a promo code, and the one look that does more. When Jay comes
  along and the battle is won (invasion, defending the farm, or an endless run that beat a boss),
  there is a 10% chance to find one brain, rolled once per battle. It is on top of the three
  wins a day with brains. New energy costs 2 brains and lasts for at most six battles, which
  find 0.6 brains on average, so buying energy to look for brains never pays.
- **Costumes:** whole outfits for the man and the woman (`scripts/costumes.gd`), only a look, in
  the Closet. One purchase covers both. Zombie 150 brains, ghost 200, demon 250, grim reaper 300,
  vampire 350, gold 500: these have to be saved up for, and none costs real money. A costume hides all
  other clothes, and putting on clothes takes it off. One without pictures isn't shown.
- **Farm dog:** sold in the shop. Up to 3 times a day it barks at a spot, and a
  tap there digs up gold, seeds or, rarely, a brain.
- **Tutorials:** a card and a bouncing zombie hand lead new players through every first
  step, from the first barn to the first invasion. Steps already taken are skipped.
  Each menu, the barn, the order board and more explain themselves the first time
  they are opened, and the first dreaming zombie and the first charged zombie stop
  the battle until the player taps them. Texts are in `scripts/guide.gd`.
- **Walk-throughs:** after the first steps the hand leads through every bigger thing once it is
  possible (`scripts/walk_throughs.gd`): seeds, placing buildings, orders, zombie jobs, feeding, changing a zombie
  with a crop, goals, land, kitchen and greenhouse. "Not now" skips one, and How to play sums them all up.
- **Settings:** volume for sounds and music, vibration, tutorials, keeping the
  screen on, larger text, signing in with Google Play Games (`addons/play_games`, offered once after the first steps, and never needed to play), and starting
  a new farm, which takes three taps. Turning tutorials on again never
  brings back what was missed. It is in the plank menu and on the intro screen.
- **Promo codes:** a field in Settings. Each code works once per farm and can give gold
  and brains. The list in `scripts/promo_codes.gd` is still empty, and anyone can read
  it, because this repository is public. Two codes for testing, for unlimited gold and
  the highest level, exist only in the builds of pull requests: `android.yml` adds them
  there, and stops any other build that has them.
- **Daily challenges:** from level 4, three small tasks for every day on the Today page of
  Goals, picked from what the farm can do. Each pays gold and 1.5% of the XP to the
  next level, and all three together pay as much again and a brain. New ones come at
  midnight, and what wasn't collected is paid then (`scripts/challenges.gd`).
- **Trophies:** eighteen big milestones, each won once: four in bronze, seven in silver and
  seven in gold. A trophy is also a decoration that the player can put on the farm. The
  shelf is in the plank menu (`scripts/trophies.gd`).
- **Harvest all:** from level 10, a card in Tools that harvests every ripe crop, one
  after the other, until the barn is full.
- **Plant all:** from level 28, a card in Tools that plows and plants every empty
  plot with the chosen seed, as far as the seeds go.
- **Watering and Zomb-Gro:** a tap on a growing crop shows its time and two buttons
  over it for as long. The watering can saves 15% of the crop's whole time, for free.
  A bag of Zomb-Gro, from level 6 and 5 for 75 gold in the shop, saves half of it.
  Each works once for every crop. Rain and Drizzle use up the watering. Watered soil
  is darker, and Zomb-Gro leaves green grains (`scripts/crop_care.gd`).
- **Upgrade menu:** everything that makes the farm better for good, in five tabs: land,
  soil, farmer, buildings and zombies. Buildings lists each upgrade that a building on
  the farm is ready for, and the next barn. Tapping a building still works too. The
  farmer and the zombies get better step by step (`scripts/knacks.gd`), from level 8
  to 72, for 4.5 million gold together:

  | Upgrade | Steps | What it does |
  | --- | --- | --- |
  | Good boots | 5, for 500 to 400,000 | Walking up to twice as fast |
  | Good gloves | 5, for 800 to 500,000 | Working up to twice as fast |
  | Wide rake | 4, for 20,000 to 1,200,000 | 2, 3, 4, then 6 plots at once, no more than two cells away |
  | Energy tank | 5, for 1,000 to 500,000 | Up to 200 energy instead of 100 |
  | Soft graves | 5, for 1,500 to 600,000 | Energy comes back up to 75% faster |

- **Better soil:** every plot starts with plain soil. Rich soil, from level 36 for
  1,500 gold a plot, brings an extra crop with one harvest in ten. Golden soil, from
  level 50 for another 6,000, also makes golden crops twice as likely (4% instead of
  2%). A tap on a growing crop shows the next soil over it, for this plot or all
  plots like it. The Upgrade menu has the same offer for the whole farm. With too
  little gold for all of them, it offers as many as the gold is enough for, those
  closest to the barn first. The soil stays with a plot that is moved, and the soil
  of a deleted plot goes to the next one that is placed. By the model behind the
  land prices, rich soil earns its price back in about 15 days and golden soil in
  about 30. Rich and golden soil for a farm of 1,000 plots cost 7.5 million gold.
- **Water all:** from level 16, a card in Tools that waters every dry crop.
- **Levels page:** a tap on the level bar shows what the levels open and
  what comes next. The player's rank grows from Greenhorn to Legend of Dead Acres.
- **Lights:** everything with a lamp, candle, bulb or fire glows softly in the dark, also Mort's lantern. The spots
  are in `assets/sprites/lamps.json`; a new picture with a lamp needs its spot there (`scripts/lamp_glow.gd`).
- **Wind and dust:** crops sway together, and plowing raises dust.
- **Luck in battle:** every hit does up to 30% more or less harm.
- **Studio clip:** the Crimson Games clip plays once each time the game opens, after
  Godot's screen and before the intro screen. It always plays through, and Home on
  the farm leads to the intro screen without it. Its sound follows the volume of the
  sound effects. There is one clip for each way of holding the phone.
- **Roadmap:** a button in the plank menu opens a page to scroll through, with a large picture and
  a poster under it for every update that is planned, downwards on an upright phone and to the right on
  one on its side, without dates (`scripts/roadmap_panel.gd`): Undead Barnyard, Pretty Paths, Haunted Orchard,
  Ghostly Pond, Midnight Market and Frostbite Peak. When an update is out, its stop turns to "Out now"
  and the next one to "Coming next". Every poster names the update's new feature and
  lists, without names, what every update brings besides: at least two new costumes for the player
  and the pets, and new farm decorations and items. Haunted Orchard, Midnight Market and Frostbite
  Peak also bring new crops and zombies, and Undead Barnyard and Ghostly Pond new craftable recipes.
- **High Score:** the player's own records, opened from the intro screen.
- **Sound:** short effects for every action, and a groan now and then. One piece
  of music for the farm and one for invasions, credited in Settings, Credits. Where
  they come from is in `assets/music/README.md` and `assets/sounds/README.md`. No
  birds or crickets in the background: Jon finds that too much noise.

## Scope for version 1 (keep it shippable)

- Farm grid, 9 crops and 4 seasonal ones, 6 zombie types, shop, three invasion maps, levels 1 to
  20, local save only.
- Cut for later: multiplayer, friends, leaderboards, in-app purchases,
  cloud save.

## Data tables to design

### Crops

Starting values, set in `scripts/prices.gd` and `scripts/farm.gd`. A new player,
or a farm saved before there was gold, starts with 50 gold.

| Crop | 5 seeds | Grow time | Sell price | XP |
| ---- | ------: | --------: | ---------: | -: |
| Carrot | free | 30 s | 2 | 1 |
| Sunflower | 10 | 2 min | 6 | 2 |
| Corn | 15 | 5 min | 10 | 4 |
| Tomato | 25 | 15 min | 18 | 7 |
| Potato | 40 | 45 min | 32 | 12 |
| Pumpkin | 75 | 2 h | 60 | 20 |
| Chili | 100 | 3 h | 80 | 27 |
| Eggplant | 140 | 5 h | 112 | 38 |
| Garlic | 200 | 8 h | 165 | 55 |
| Artichoke | 250 | 10 h | 210 | 70 |
| Beet | 300 | 12 h | 260 | 85 |
| Pineapple | 400 | 16 h | 345 | 112 |
| Ghost pepper | 500 | 20 h | 440 | 140 |
| Dragon fruit | 600 | 24 h | 540 | 170 |

### Weekly events

Set in `scripts/weekly_events.gd`. From level 4 on, every week from Monday to Sunday
has one of six themes, in turns. Its task has three steps: gold (60 for each level),
2 brains, and a decoration that is never sold. Someone who already has it gets 5 brains.
Rewards that wait when the week ends are paid out.

| Event | Task at level 10 | Better all week | Prize |
| ----- | ---------------- | --------------- | ----- |
| Harvest Fair | Harvest 120 crops | Harvests: 25% more XP | Prize pumpkin |
| Market Week | Earn 4,000 gold | Crops sell for 20% more | Lucky coin |
| Rain Dance | Water 50 crops | Watering saves twice the time | Frog pond |
| Moon Nights | Grow 5 zombies | Graves 25% sooner | Moon lamp |
| Battle Week | Win 5 invasions | Wins: 25% more gold | Victory flag |
| Parcel Rush | Fill 8 orders | Orders: 25% more gold | Parcel pile |

### Zombies

Set in `scripts/zombie_types.gd`.

| Zombie | Level | Corpse | Grow time | Health | Damage | In invasions | On the farm |
| ------ | ----: | -----: | --------: | -----: | -----: | ------------ | ----------- |
| Shambo | 2 | 20 | 2 min | 60 | 10 | Never distracted | Harvests |
| Drizzle | 4 | 40 | 5 min | 60 | 12 | Splashes those behind | Waters: skips 15% of a crop's time |
| Pip | 6 | 60 | 10 min | 50 | 14 | Throws from far away | Plants the chosen seed |
| Mort | 10 | 150 | 40 min | 75 | 20 | 50% stronger at night | Tends graves: 10% sooner |
| Brutus | 14 | 300 | 2 h | 220 | 32 | Knocks guards back | Plows |
| Farmhand | 18 | 500, see below | 3 h | 200 | 26 | Stabs the one behind too | Plows, plants and harvests |
| Sprig | 20 | 450 | 1 h | 140 | 16 | Every hit heals the most hurt zombie | Feeds: skips 10% of a crop's time |

Each of the seven holds the tool for its job and walks to where the work is. Watering, Sprig's
feeding and the player's own Zomb-Gro each work once for every crop. Until 1.0.9 there were
twelve kinds. The ones that looked like a crop turn into one of the seven, changed by that crop
(`ZombieTypes.FORMER`): Tommy into a Juicy Drizzle, Corny into a Buttery Pip, Punkin into a
Glowing Brutus, Rooty into a Crunchy Sprig, Cobb into a Buttery Farmhand, Beamer into a Sunny
Sprig and Wisp into a Ghostly Farmhand. Shroomy, half a mushroom already, became Mort the grave keeper. In simulated battles the seven plain kinds win as often
as the twelve did, up to Captain Brack after 20 wins. The higher ranks need zombies changed by
the late crops.

The player's level limits the farmhands, not the land: one from level 18, and one more at
levels 38, 58, 78 and 100 (`farmhand_2` to `farmhand_5` in `scripts/unlocks.gd`). Those in a grave
count. Each one the player has makes the next cost 250 gold more: 500, 750, 1000, 1250, 1500.
One that takes the place of another costs the same again, and a farm that has more keeps them. His special move, the
fork charge, stabs everyone in front.

| Crop | Mutation beside a grave | As a helper too | Meal before an invasion |
| ---- | ----------------------- | --------------- | ----------------------- |
| Carrot | Crunchy: 25% faster | Every tenth harvest gives a seed back | +30% speed |
| Sunflower | Sunny: 10% faster and stronger | Harvests give 10% more XP | Stays focused |
| Corn | Buttery: 20% stronger |  | +30% damage |
| Tomato | Juicy: 20% more health |  | Hits faster |
| Strawberry | Sweet: 20% faster, 15% more health |  | +45% speed |
| Melon | Splashy: 25% more health |  | +40% health |
| Grapes | Fizzy: 15% faster and stronger |  | +40% damage |
| Frost cabbage | Frosty: 15% stronger, 10% more health |  | -35% harm |
| Potato | Spuddy: 45% more health, a little slower |  | +30% health |
| Pumpkin | Glowing: 20% more health and stronger | Harvests pay 10% extra gold | -25% harm |
| Chili | Fiery: 50% stronger |  | +55% damage |
| Eggplant | Velvety: 60% more health |  | +55% health |
| Brain berry | Brainy: 25% more health, faster and stronger |  | +70% damage |
| Garlic | Stinky: 40% more health, 30% stronger |  | -45% harm |
| Artichoke | Armored: 60% more health, 25% stronger |  | -55% harm |
| Beet | Beefy: 70% more health, 30% stronger |  | +70% health |
| Pineapple | Spiky: 50% more health, 60% stronger |  | +85% damage |
| Ghost pepper | Ghostly: 35% faster, 40% more health, 60% stronger | Golden crops come up half again as often | Hits much faster |
| Dragon fruit | Fierce: 25% faster, 75% more health and stronger |  | +100% health |

The later a crop, the stronger the zombies it makes.

Brain berry seeds are never sold. From level 28 on, 1 or 2 harvests in 100 hide one.
A berry takes 6 hours, sells for 220 gold, gives 70 XP and holds a brain. The dog,
the order board and the daily challenges leave it alone.

### Zombie teams

Set in `scripts/teams.gd`. Everyone in the line gains from every complete team, in
invasions, the endless invasion and raids. The Teams button is in the Invasion menu.

| Team | Members | Gives everyone |
| ---- | ------- | -------------- |
| Triplets | Three of one kind | Hits 10% faster |
| Early Birds | Shambo, Drizzle, Pip | 10% more health |
| Night Shift | Shambo, Drizzle, Mort | Special moves 30% sooner |
| Field Crew | Shambo, Pip, Brutus | 10% more damage |
| Wrecking Crew | Drizzle, Brutus, Farmhand | 15% more damage |
| Green Thumbs | Pip, Mort, Sprig | 10% less harm |
| Old Guard | Brutus, Farmhand, Sprig | 15% more health |
| Big Parade | All seven kinds | 15% more damage |

### Shop

Starting values, set in `scripts/prices.gd`.

| Item | Gold |
| ---- | ---: |
| Shop | free |
| Land: 6 x 6 to 10 x 10 | 100, 300, 800, 5000, 15000 |
| Land: 12, 14, 16, 18, 20, 22 | 50000, 120000, 250000, 450000, 700000, 1000000 |
| Land: 24, 26, 28, 30, 32 | 1400000, 1900000, 2500000, 3200000, 4000000 |
| Zombie hotel | 1500000 |
| Gold Shambo | 50000 |
| Windmill | 12000 |
| Sentry fence | 5000 |
| Wheelbarrow | 4000 |
| Fountain | 2000 |
| Fancy bush | 3000 |
| House | 400 |
| Farm dog | 300 |
| Cat | 300 |
| Greenhouse | 800 |
| Kitchen | 250 |
| Silo | 200 |
| Lamp post | 150 |
| Grave | 75 |
| 5 bags of Zomb-Gro | 75 |
| Well | 100 |
| Order board, scarecrow | 50 |
| Oak tree | 40 |
| Dead tree | 30 |
| Hay bale | 20 |
| Gate, bush, sign | 15 |
| Flowers, rock | 10 |
| Fence, any corner | 5 |

### Decoration sets

Six decorations that belong together, in `scripts/decor_sets.gd`. They are only pretty. A whole set opens at one
level and its pieces are bought one by one, in the Sets tab of the shop. A set stays hidden everywhere until the
pictures of all its pieces are in the game.

| Level | Set | Pieces and gold | Whole set |
| ----: | --- | --------------- | --------: |
| 8 | Harvest Corner | milk cans 30, turnip pile 40, corn bundle 50, pie stand 60, weather vane 80, old tractor 120 | 380 |
| 14 | Graveyard Garden | skull candles 150, old tombstone 200, raven perch 250, bone bench 300, coffin flowers 400, tiny crypt 600 | 1900 |
| 24 | Backyard Picnic | lawn chair 600, cool box 800, sun umbrella 1000, smoky grill 1200, picnic table 1500, slime pool 2500 | 7600 |
| 34 | Witch's Nook | toadstools 2000, broom rack 2500, potion shelf 3000, crystal ball 4000, big cauldron 5000, crooked hut 8000 | 24500 |
| 56 | Creaky Carnival | popcorn cart 10000, duck game 12000, strong bell 15000, jack in a box 20000, ticket booth 25000, ferris wheel 40000 | 122000 |
| 74 | Royal Crypt | royal banner 40000, golden urn 50000, Knight's armor 60000, jewel chest 80000, bone throne 100000, King's tomb 170000 | 500000 |

### Sizes of decorations

Most cover one tile. These cover more, as `span` in `Structure.CATALOG` (columns x rows). Turned around, a long one
runs the other way. Decorations of older farms that don't fit any more wait under Building. A shop, kitchen, windmill
or silo from when they took one tile moves to the nearest free spot instead, and stays as it is on a full farm
(`FarmSaver`).

| Tiles | Decorations |
| ----- | ----------- |
| 2 x 3 | Ferris wheel, King's tomb |
| 2 x 2 | fountain, frog pond, tiny crypt, picnic table, slime pool, crooked hut, duck game, ticket booth |
| 1 x 2 | old tractor, pie stand, bone bench, coffin flowers |

### Levels

Harvesting and orders earn XP. Set in `scripts/experience.gd`.

| To reach level | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| -------------- | -: | -: | -: | -: | -: | -: | -: | -: | -: |
| XP needed | 10 | 25 | 60 | 130 | 230 | 380 | 600 | 900 | 1300 |

| To reach level | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 |
| -------------- | -: | -: | -: | -: | -: | -: | -: | -: | -: | -: |
| XP needed | 1800 | 2500 | 3400 | 4500 | 6000 | 8000 | 10500 | 13500 | 17000 | 21000 |

New things and rewards come at every second level only. What each level unlocks, set in `scripts/unlocks.gd`. Things a player already
owns always work, and farms from before 0.57.0 keep all that they had reached.

| Level | Unlocks |
| ----: | ------- |
| 2 | Grave, Shambo, corn, well, order board, hay bale |
| 4 | Drizzle, tomato, the seasonal crops, scarecrow, oak tree |
| 6 | Pip, silo, Zomb-Gro, dead tree, farm dog, cat |
| 8 | Potato, kitchen, Harvest Corner set |
| 10 | Mort, house, harvest all |
| 12 | Pumpkin, greenhouse |
| 14 | Brutus, zombie training, Graveyard Garden set |
| 16 | Water all, lamp post |
| 18 | Farmhand, fountain |
| 20 | Chili, Sprig |
| 22 | Land for 9 x 9, wheelbarrow |
| 24 | Eggplant, Backyard Picnic set |
| 26 | Monster barn, sentry fence |
| 28 | Plant all, brain berry seeds in harvests |
| 30 | Land for 10 x 10 |
| 32 | Garlic |
| 34 | Windmill, Witch's Nook set |
| 36 | Fancy bush |
| 38 | Artichoke |
| 40 | Gold Shambo |
| 42, 54 | Better well, best well |
| 44, 58 | Better kitchen, best kitchen |
| 46 | Beet |
| 56 | Creaky Carnival set |
| 60 | Zombie errands |
| 50 | Captain Brack's swamp, prestige |
| 46, 62 | Better greenhouse, best greenhouse |
| 48, 66 | Better sentry, best sentry |
| 62 | Pineapple |
| 70 | Ghost pepper |
| 74 | Royal Crypt set |
| 80 | Dragon fruit |
| 90 | Zombie hotel |
| 40, 46, 52, 58, 64, 70 | Land for 12 x 12, 14, 16, 18, 20 and 22 |
| 76, 82, 88, 94, 100 | Land for 24 x 24, 26, 28, 30 and 32 |

The last level is 100. From level 20 on, every level needs 150 XP more than the one
before. Farms get much larger from level 40 on, so from there it is 5,150 XP more each time, up to 328,000
for the last one. By estimate, someone who plays 10 minutes three times a day gets to level 40 in 7 weeks and to
level 100 in 5 months. Every second level gives a
brain, and every tenth one 3. From level 22 on, every second level also pays 25 gold
for each of its number, and adds a small bonus for good, in turns (`scripts/perks.gd`):
more gold for harvests, more room in the barn, faster crops and stronger zombies.
Every tenth level is a chest instead: 250 gold for each of its number and two more
trainings for every zombie.

### Goals

Set in `scripts/goals.gd`. Each step is the number to reach, then what it pays. After the
last step come extra rounds without an end: the number doubles every time, and each pays
the brains of the last step and its gold, or 15 of the best crop if that is more.

| Goal | Steps |
| ---- | ----- |
| Harvest crops | 25: 40 gold. 100: 100 gold, 1 brain. 500: 300 gold, 2 brains. 2000: 1000 gold, 5 brains. 10000: 10000 gold, 10 brains. 30000: 50000 gold, 20 brains |
| Harvest pumpkins | 10: 100 gold. 100: 400 gold, 2 brains. 500: 1200 gold, 5 brains |
| Harvest artichokes, from level 38 | 25: 1500 gold, 1 brain. 150: 6000 gold, 4 brains. 750: 20000 gold, 8 brains |
| Harvest pineapples, from level 62 | 25: 3000 gold, 2 brains. 150: 12000 gold, 5 brains. 750: 35000 gold, 10 brains |
| Harvest dragon fruits, from level 80 | 25: 5000 gold, 3 brains. 150: 20000 gold, 8 brains. 750: 60000 gold, 15 brains |
| Earn gold | 500: 1 brain. 2500: 2 brains. 10000: 4 brains. 50000: 10 brains. 500000: 15 brains. 2000000: 20 brains. 5000000: 30 brains |
| Fill orders | 3: 60 gold. 15: 200 gold, 1 brain. 50: 600 gold, 3 brains. 200: 10000 gold, 8 brains. 600: 40000 gold, 15 brains |
| Grow zombies | 3: 50 gold. 10: 150 gold, 1 brain. 30: 400 gold, 2 brains. 100: 1200 gold, 5 brains. 250: 15000 gold, 10 brains |
| Grow mutated zombies | 1: 50 gold, 1 brain. 3: 200 gold, 1 brain. 10: 600 gold, 3 brains |
| Win invasions | 1: 50 gold. 10: 250 gold, 2 brains. 30: 700 gold, 3 brains. 100: 2000 gold, 8 brains. 300: 15000 gold, 12 brains. 800: 50000 gold, 20 brains |
| Beat bosses | 1: 150 gold, 1 brain. 5: 400 gold, 2 brains. 25: 1500 gold, 5 brains. 150: 20000 gold, 12 brains |
| Win with nobody knocked out | 1: 80 gold. 10: 300 gold, 2 brains. 30: 800 gold, 4 brains |
| Win with only Shambos | 1: 100 gold, 1 brain. 5: 300 gold, 2 brains |
| Use special moves | 10: 80 gold. 50: 250 gold, 1 brain. 250: 800 gold, 3 brains. 1500: 10000 gold, 8 brains |
| Finish errands | 3: 5000 gold, 1 brain. 30: 20000 gold, 5 brains. 150: 60000 gold, 15 brains |
| Open daily presents | 3: 60 gold. 14: 250 gold, 2 brains. 60: 1000 gold, 5 brains. 180: 15000 gold, 12 brains. 365: 50000 gold, 25 brains |

### Zombie errands

From level 60, zombies who have nothing to do can leave for 8 hours, one to each of three places
(`scripts/errands.gd`). The game picks the free zombie with the most stars: nobody with a job, and
nobody in the line for the next invasion. Every star adds 10% to gold and seeds. A brain doesn't
bring them home sooner.

| Place | Brings |
| ----- | ------ |
| Ghost town | Gold, as much as 15 of the best crop are worth |
| Seed fair | 40 seeds of one of the three best crops |
| Deep woods | A brain (50%), 2 brain berry seeds (35%) or a garden gnome (15%), a decoration nobody sells |

### Crop mastery and golden crops

A crop earns up to five stars for its harvests: 25, 100, 300, 800 and 2000. Crops
that take 5 minutes or less need twice as many, and those that take longer than 45
minutes need 0.4 times as many. Each star pays 4% more gold and takes 3% off the
growing time, and pays 100 gold for each star the crop has then. The Mastery page
is in Goals. It lists every crop, those of later levels with the level they need. Set in `scripts/mastery.gd`.

One crop in 50 turns out golden. It shows only once it is ripe, and pays ten times
its price on top of the crop itself (`GOLDEN_CHANCE` and `GOLDEN_PRICE` in
`scripts/farm.gd`).

### Mixed harvest

From level 4, every different crop harvested on one day adds 3% gold to all harvests until
midnight, up to 30% for ten crops (`scripts/mixed_harvest.gd`). A crop counts after one
harvest for every 20 plots of the farm, and never needs more than 20.

### Invasion maps

Four, set in `scripts/rival.gd`. Each farm gets better guarded with every win on
it, up to 20 wins. Each win adds 14% to the guards' health and 9% to their damage.
Every two wins or so bring one more guard.

| Farm | Opens after | Guards | Compared with Old Pete's | Gold | Brains | XP |
| ---- | ----------- | -----: | -----------------------: | ---: | -----: | -: |
| Old Pete's farm | Start | 3 to 10 | 1x | 60, +20 per win | 1 | 15 |
| Grandpa Plum's orchard | 3 wins at Old Pete's | 5 to 11, half throw tomatoes | 1.65x | 140, +25 per win | 2 | 35 |
| Baron Bristle's ranch | 3 wins at Grandpa Plum's | 6 to 12 | 1.75x | 260, +35 per win | 3 | 70 |
| Captain Brack's swamp | 3 wins at Baron Bristle's and level 50 | 6 to 12 | 2.9x | 500, +45 per win | 3 | 130 |

Grandpa Plum comes out last, throws pumpkins and has 5 times a guard's health.
Baron Bristle hits everyone close by and has 9 times the health. Captain Brack has 8 times
the health, and everyone there except the throwers has a shield, shown at
the health bar: only 35% of the harm from Pip and the seed storm gets past it. Every
hit wears the shield down, and it breaks after taking 40% of the health behind it. In simulated battles at level 50 a mixed
army beats the farm after 20 wins, and one full of throwers doesn't.

Old Pete's farm in numbers:

| Wins so far | Guards | Gold | Brains | XP |
| ----------: | --------: | ---: | -----: | -: |
| 0 | 3 | 60 | 1 | 15 |
| 5 | 6 | 160 | 2 | 40 |
| 10 | 8 | 260 | 3 | 65 |
| 20 | 10 | 460 | 5 | 115 |

A lost invasion pays 4 gold for every farmhand beaten.

### What keeps the game going

- **Growing rewards** (`scripts/rewards.gd`): presents, the sentry fence and prizes are
  worth a number of the player's best crop. Loot from invasions and raids grows with the
  square root of its price, to 2.3 times with garlic and 3.7 times with ghost peppers. Orders are twice as large from level 20, three times
  from 30 and five times from 50. Their XP stays as it was.
- **Brains for three wins a day** (`scripts/brain_days.gd`): later wins pay gold and XP.
  Before, 2 brains for new energy brought home ten or more, without end.
- **Ranks:** after 20 wins on a farm the player can raise it to rank 1, and three wins on the
  highest rank open the next, up to rank 5. Guards are 1.25, 1.5, 1.75, 2 and 2.25 times as
  strong, and each rank adds 25% gold and XP. In simulated battles Bristle's 1.5 times
  falls to an army with 10 trainings each, and 2 times to one with 20.
- **Crop of the day** (`scripts/crop_of_day.gd`): from level 4, one crop sells for twice as much every
  day. It is one of the five after the two best ones, so older seeds are useful again.

### Building upgrades

A place for the gold that is left over after level 40. Every single building is upgraded on
its own, by tapping it, and keeps its level when it is deleted and placed again. Set in
`scripts/upgrades.gd`.

| Building | At first | Second level | Third level |
| -------- | -------- | ------------ | ----------- |
| Well | Crops around it 25% faster | 40% faster, 10000 gold | Reaches 2 tiles, 60000 gold |
| Kitchen | 1 portion | Up to 2 portions, 15000 gold | Up to 4 portions, 100000 gold |
| Greenhouse | 5 crops in 30 minutes | 10 crops, 10000 gold | 20 crops in 20 minutes, 40000 gold |
| Sentry fence | 8 best crops' worth every 8 hours | 12 every 6 hours, 25000 gold | 24 every 6 hours, 150000 gold |

One of each with every upgrade costs 410000 gold, and all the land past 10 x 10 15.6 million.

### Endless invasion

Opens after a win at Baron Bristle's (`scripts/endless_invasion.gd`). The first wave
has 3 guards, twice as strong as Old Pete's first ones. Each wave adds 8% health and
6% damage, and every second wave a guard, up to 8. Grandpa Plum and Baron Bristle take
turns leading every fifth wave. Zombies get a quarter of their health back between
waves. A beaten wave pays 20 gold plus 10 for its number, and XP 4 times its number.
The bosses pay 1, 2, 3 brains and so on. The best wave is in High Score.
Waves 10, 20, 30 and so on pay a prize the first time: 5 brains and 20 of the best crop's price for every
ten waves. Simulated armies reach wave 8 at level 10, 22 at level 40 and 29 with all trainings.

Every week has another rule in turn (`scripts/endless_week.gd`): faster guards, tougher ones,
only throwers, two more in each wave, or no rest between waves. Waves 5, 10, 15 and so on up to
30 win prizes once a week: 2 to 8 brains, and the worth of 10 to 60 of the best crop.

### Raids

From level 16, and after a win somewhere, a neighbor raids the farm every 18 to 30
hours, while the player is there (`scripts/raids.gd`, `scripts/raid.gd`). They are 15%
weaker than at home and come without the farmer. A sentry fence keeps two of them out.
Defending costs no energy and nobody has to rest after it. A win pays half the gold and
XP of an invasion there and one brain. Nothing is ever lost.

### Personalities

Every zombie rises with one of nine (`scripts/natures.gd`): Brave, Lazy,
Quick, Hungry, Grumpy, Dreamy, Busy, Lucky and Tough. Older zombies get one when the
farm is opened. For 15 brains a zombie draws one of the other eight.

### From level 1 to 100

A simulated player reaches level 6 on the first day, level 40, the last one with
something to unlock, after 2 to 3 months, and level 100 after 6 to 9 months of two to four
visits of 10 minutes a day. From level 20 on every level needs 150 XP more than the one
before. The trainings, and boosters, are what late gold goes to. Nobody has played it yet.

### Farm photo

A button behind the planks hides everything but the farm. The picture goes to the
phone's gallery, in Pictures/Dead Acres, and can be shared from there (Android 10 or
later, `scripts/photo_mode.gd`, `scripts/photos.gd`, `addons/reminders`).

### Prestige

From level 50 on the player can prestige: begin again at level 1 (`scripts/prestige.gd`, in
Settings). It brings harvest moons and brains, more for those who wait:

| From level | Harvest moons | Brains |
| ---------- | ------------- | ------ |
| 50 | 1 | 10 |
| 75 | 2 | 30 |
| 100 | 3 | 75 |

A moon gives 20% more gold for every harvest and levels that take 20% less XP, up to three
moons. Every moon, also a later one, brings one gift of the player's choice
(`scripts/moon_panel.gd`), each of them up to three times: 15% more gold for every harvest,
crops that grow 8% faster, or zombies who are 10% tougher and stronger. By estimate, three
prestiges at level 50 take as long as one at level 100, and all nine gifts come about a month
sooner at level 100. The brains make up for the level rewards of the shorter farms.

- Stays: brains, clothes, costumes, pets with their training and a free house, trophies, event
  prizes, statues, the zombie collection, records, goals, crop mastery, and whatever was paid for
  with brains. The best zombie comes along.
- Stays behind: land, gold, seeds, crops, buildings, decorations and upgrades bought with gold,
  and the other zombies. The neighbors have to be beaten again.

What shows it:

- A badge under the level, with the number on it: bronze from 1, silver from 3, gold from 5 and a
  blood moon from 10. A tap on it tells about the next prestige.
- A title, in High Score and on farm photos: Grave Farmer (1), Night Sower (2), Crypt Keeper (3),
  Moon Reaper (5), Lord of the Crypt (7), Blood Moon Legend (10).
- The moon monument, a free decoration that gains a piece with each of the first ten prestiges.

The first prestige wins a gold trophy.

A new farm can also have one rule that makes it harder, as long as that farm lasts
(`scripts/farm_rules.gd`): crops take 25% longer, seeds cost twice as much, or the neighbors'
guards are 30% tougher and stronger. Every moon then brings two gifts instead of one.

### Legend stars

At level 100 XP goes on: every 333,150 is a legend star with 5 brains, without an end. The
stars stay on a new farm and count in High Score.

### Zombie collection

The Zompedia has a tab with every kind of zombie and the 19 ways each can turn out, 133 in
all (`Army.collect`, `scripts/collection_panel.gd`). Each shows that zombie's own picture with
its name, a dark shape named "???" until it is found, or only a shape in a chained box while its
crop is locked. A tap on a found one shows it large. 4, 8, 12 and 16 of one kind win a few brains
(`Army.PRIZES`).

All 19 win 50 brains and a full marble statue of that zombie, with confetti and a window that
offers to place it (`Farm._unveil_statue()`). It is free, waits in Building under Decor, and is only a
decoration. A farm that had all 19 before gets it when it opens. A new farm at level 100 keeps the
collection and gets its statues back to place again.

### Zombie hotel

One to a farm, from level 90, on 3 x 3 fields. It has beds for 10 more zombies, and
those who were knocked out get up in half the time. Taking it away sends nobody off, but
no new zombie rises while the farm is over its limit.

### Welcome back

After 20 minutes or more away, a screen tells what happened (`scripts/homecoming.gd`).
The helpers do every job they find once: harvest, plow, plant and water.

### Turning the phone

The game turns with the phone (`scripts/shape.gd`). Upright it is laid out for a screen of
1080 x 1920, on its side for 2000 x 1200. On its side the menus slide in from the right,
long windows scroll, and the first screen has its own wide picture. A battle is fought on
a ground of the same size either way, so it goes the same however the phone is held, and
turning in the middle of anything loses nothing.

### Older phones and the battery

The game draws 60 times a second after a touch and in battles, and 30 times when the farm
just lives (`scripts/pace.gd`). Save battery in Settings makes that 30 all the time and
leaves out rain, snow, fog, petals and fireflies. Crops and zombies never wait for the
drawing. Pictures in a menu load when it opens (`scripts/lazy_picture.gd`), and the first
screen loads the meadow ahead. Pass a Callable to `PictureCard` or `HudStyle.picture` for a
new menu.
