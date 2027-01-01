class_name HowToSteps
extends RefCounted
## The page on how to play, step by step: what to tap, one thing after the other. By the titles
## in HowToPanel.PARTS. Everything that a tip explains once can be read again here.

const ALL: Dictionary[String, Array] = {
	"Your screen": [
		"Tap the star at the top left to see your level and what comes next.",
		"The bolt is your zombies' energy. Only invasions use it up. Tap it for boosters.",
		"Gold and brains are at the top right. Tap one to see its page in the Store. Under them are the Store and the pencil for moving things.",
		"The round clock at the top left shows the season. Tap it to read more.",
		"Tap the bag at the bottom left to pick a seed.",
		"Tap the planks at the bottom right for all the other menus.",
		"Drag with one finger to look around, and spread two fingers to zoom in.",
	],
	"Plots": [
		"Tap the planks at the bottom right, and then Building.",
		"Tap Plot. Plots are free.",
		"Tap the grass in every spot where you want one.",
		"Tap Done.",
	],
	"Crops": [
		"Tap an empty plot. Your farmer walks there and plows it.",
		"Tap it again and pick a seed. Carrots are free and never run out.",
		"Tap or swipe more plowed plots to plant them too, and then tap Done.",
		"Wait until the crop is ripe. Tap it to see how long it still needs.",
		"Tap or swipe ripe crops to harvest them. They go to your barn.",
	],
	"Faster crops": [
		"Tap a crop that is still growing.",
		"Tap the watering can over it. It works once for each crop.",
		"The shop sells Zomb-Gro. Tap the bag over the crop to use one.",
		"Buy a well in the shop and place it beside your plots, so that they grow faster.",
		"Plant crops in their own season. Then they ripen 25% faster.",
	],
	"Gold": [
		"Harvest something. It is stored in your barn.",
		"Tap the barn on your farm.",
		"Tap Sell 1 or Sell all beside a crop, or the large button to sell everything.",
		"Crops with a green +20% tag sell for more this season, and the crop of the day for twice as much.",
		"When you have enough gold, buy a bigger barn in the same window.",
	],
	"Shop and Store": [
		"Tap the shop on your farm. If you have none yet, it is free under Building.",
		"Tap something to choose it, and then tap Buy.",
		"Seeds are now in the bag at the bottom left. Buildings wait under Building until you place them.",
		"For boosters, tap Store at the top right. Each one helps you for half an hour.",
	],
	"Levels": [
		"Harvest, fill orders, cook and win invasions to get XP.",
		"Watch the bar beside the star at the top left. When it is full, you reach the next level.",
		"Tap the star to see what every level opens up.",
	],
	"Orders": [
		"Buy an order board in the shop and place it.",
		"Tap the board. Tap Send when your barn has what a neighbor wants.",
		"Tap Swap if you don't like an order.",
	],
	"Dishes": [
		"Buy a kitchen in the shop and place it.",
		"Tap the kitchen, and then Cook beside a dish.",
		"Tap the kitchen again when the dish is ready to get the gold.",
	],
	"Hats and clothes": [
		"Tap the planks, and then Closet.",
		"Choose a tab, such as Hats or Costumes.",
		"Tap something to try it on.",
		"Tap Buy to keep it. What you own is put on with one tap.",
		"Plant a crop for the first time to win its hat.",
	],
	"Zombies": [
		"Buy a grave in the shop and place it.",
		"Tap the empty grave, choose who to bury and tap Buy.",
		"Wait until the grave is ready, and then tap it. Your zombie climbs out.",
		"Tap the planks, and then Zombies, to see your army.",
		"Tap a zombie there to name it, feed it, train it or change its hat.",
	],
	"Zombie jobs": [
		"Tap the planks, and then Zombies.",
		"Tap the zombie that should work.",
		"Tap the button that says Off duty. Now it helps on your farm.",
		"It keeps working while you are away, and it can still join invasions.",
		"Tap the same button again to give it a rest.",
	],
	"Changed zombies": [
		"Place a plot right beside a grave, so that both share an edge.",
		"Plant a crop there. The later a crop opens up, the stronger the zombies it makes.",
		"Bury someone in the grave while the crop still stands there.",
		"Now you can harvest the crop. The zombie has a 1 in 5 chance to rise changed.",
		"If it worked, a hand of that crop reaches out of the ripe grave. Tap it to see who climbs out.",
		"Open the Zompedia. Plants tells you what every crop does, and Collection what you have found.",
		"In the Collection, tap a kind of zombie and then one you have found to see it large.",
		"Once you have found all 19 of one kind, you win 50 brains and its marble statue. It waits under Building, in Decor, and costs nothing.",
	],
	"Room for zombies": [
		"Tap the planks, and then Zombies. The number at the top says how many fit on your farm.",
		"Tap your barn to buy a bigger one. More zombies can live on your farm then.",
		"Buy more land under Upgrade to have more zombies of one kind.",
		"Farmhands depend on your level: one at level 18, and one more at levels 38, 58, 78 and 100. Each one you have makes the next cost 250 gold more.",
		"To let one go, tap it under Zombies, and then tap Let it go. You see what is lost before you agree. A quarter of its basic price comes back.",
		"Switch on Favorite for those you want to keep. They can't be let go, and a heart marks them.",
		"A zombie on an errand can be let go once it is back.",
	],
	"Invasions": [
		"Tap the planks, and then Invasion.",
		"Choose a neighbor at the top. The next ones open up when you win.",
		"Tap at least 3 zombies to send them. Drag them to change who goes first.",
		"Tap Teams to send zombies who are stronger together.",
		"Tap Invade. Your zombies fight by themselves.",
		"Tap a zombie that dreams of brains to wake it, and one with a bolt to use its special move.",
	],
	"Pets": [
		"Buy a dog house or a cat house in the shop.",
		"Tap the planks, then Building, and place the house. Your pet moves in.",
		"Tap your pet or its house.",
		"Switch on Fights in invasions to take it along. Without the double collar, only one pet can go.",
		"Tap Train to make it stronger for good.",
		"Choose another look for it in the Closet, under Pets.",
	],
	"Raids": [
		"Win an invasion. From then on, neighbors come now and then.",
		"Keep at least 3 rested zombies in the line under Invasion. They defend your farm.",
		"When a raid comes, tap Defend the farm.",
		"Tap your zombies in the fight, just as in an invasion.",
	],
	"Brains": [
		"Win invasions. The first three wins of a day bring brains.",
		"Collect goals, daily challenges and the presents of each day.",
		"Spend them in the Store and in the Closet.",
		"A brain also wakes a knocked out zombie. Tap it under Zombies.",
	],
	"Goals": [
		"Tap the planks, and then Goals.",
		"Choose a tab: Today has three challenges, Goals the long ones, and Mastery the stars of your crops.",
		"Tap Collect beside everything you have reached.",
		"Harvest a crop often to give it stars. Every star makes it pay more and grow faster.",
	],
	"Better for good": [
		"Tap the planks, and then Upgrade.",
		"Choose a tab: Land, Soil, Farmer, Buildings or Zombies.",
		"Tap what you want, and then tap Buy.",
	],
	"Move things": [
		"Tap the pencil under the Store.",
		"Tap a plot, building or decoration to pick it up.",
		"Drag it to its new spot, or tap Rotate or Delete.",
		"Tap Done when you like your farm.",
	],
	"Prestige": [
		"Reach level 50. You get one harvest moon then, two from level 75 and three at level 100.",
		"Gold and everything you bought with it stay behind. Brains, clothes, pets and prizes come along.",
		"Tap the planks, then Settings, and then Prestige.",
		"Choose a rule that makes your next farm harder, for twice as many gifts, or no rule.",
		"Choose a gift for every moon. Gifts stay for good.",
		"Place your moon monument from Building, under Decor.",
	],
	"Roadmap": [
		"Tap the planks, and then Roadmap.",
		"Scroll down to see every update that is planned.",
	],
	"Seasons": [
		"Tap the round clock at the top left.",
		"Tap a quarter of the clock to see what that season does.",
		"Look for the round sign on your seeds. It shows the season of each crop.",
		"Plant a crop in its own season to grow it 25% faster.",
		"Sell it in the season across the clock for 20% more. Then it has a green tag.",
		"A greenhouse grows seasonal crops all year.",
	],
	"Errands": [
		"Keep some zombies without a job and out of the line for the invasion.",
		"Tap the planks, then Zombies, and then Errands.",
		"Tap Send beside a place. The zombie is gone for 8 hours.",
		"Come back later to see what it brought.",
	],
}


## The steps of a topic, without those about something this level hasn't opened yet.
static func of(topic: String, level: int) -> Array:
	return ALL[topic].map(func(step: String) -> String: return Secret.known(step, level)).filter(func(step: String) -> bool: return not step.is_empty())
