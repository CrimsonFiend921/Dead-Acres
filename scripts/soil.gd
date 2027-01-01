class_name Soil
extends RefCounted
## The soil of a plot. The player improves it with gold, one plot at a time or many at
## once, and it stays with the plot. The levels it opens at are in Unlocks.

enum { PLAIN, RICH, GOLDEN }

const TOP := GOLDEN
const IDS: Array[StringName] = [&"", &"rich_soil", &"golden_soil"]
const TITLES: Array[String] = ["", "Rich soil", "Golden soil"]
## For one plot, from the soil before it.
const PRICES: Array[int] = [0, 1500, 6000]
const TEXTS: Array[String] = ["",
	"One harvest in ten brings an extra crop.",
	"Golden crops come up twice as often, and one harvest in ten still brings an extra crop."]
## The chance for an extra crop with each harvest, and how much likelier a golden crop is.
const EXTRA_CHANCE: Array[float] = [0.0, 0.1, 0.1]
const GOLDEN_TIMES: Array[float] = [1.0, 1.0, 2.0]
## Under this name the inventory keeps the soil of deleted plots.
const KEPT := &"plot"

## All the same size: before plowing, plowed, and after the watering can.
const DRY: Array[Texture2D] = [
	preload("res://assets/sprites/terrain/dirt_plot_dry.png"),
	preload("res://assets/sprites/terrain/rich_plot_dry.png"),
	preload("res://assets/sprites/terrain/golden_plot_dry.png")]
## The first one with two small stones and a tuft of straw, for a few of the plots.
const STONES := preload("res://assets/sprites/terrain/dirt_plot_dry_stones.png")
const PLOWED: Array[Texture2D] = [
	preload("res://assets/sprites/terrain/dirt_plot_empty.png"),
	preload("res://assets/sprites/terrain/rich_plot_empty.png"),
	preload("res://assets/sprites/terrain/golden_plot_empty.png")]
const WET: Array[Texture2D] = [
	preload("res://assets/sprites/terrain/dirt_plot_wet.png"),
	preload("res://assets/sprites/terrain/rich_plot_wet.png"),
	preload("res://assets/sprites/terrain/golden_plot_wet.png")]


static func level_of(soil: int) -> int:
	return Unlocks.level_of(IDS[soil])
