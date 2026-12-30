class_name ToolPicker
extends GridContainer
## The tool cards in the bottom menu: jobs all over the farm.

signal move_pressed
signal dig_pressed
signal harvest_pressed
signal plant_pressed
signal water_pressed
signal soil_pressed

const HARVEST_ALL := &"harvest_all"
const HARVEST_TITLE := "Harvest all"
const PLANT_ALL := &"plant_all"
const PLANT_TITLE := "Plant all"
const SOIL_TITLE := "Better soil"
const PLANT_PICTURE := preload("res://assets/sprites/tools/seed_pack.png")
const HARVEST_PICTURE := preload("res://assets/sprites/tools/harvest_basket.png")

var _move := PictureCard.new("Move", preload("res://assets/sprites/tools/move.png"))
var _dig := PictureCard.new("Dig up", preload("res://assets/sprites/tools/shovel.png"))
var _harvest := PictureCard.new(HARVEST_TITLE, HARVEST_PICTURE)
var _plant := PictureCard.new(PLANT_TITLE, PLANT_PICTURE)
var _water := PictureCard.new(CropCare.WATER_ALL_TITLE, CropCare.CAN)
var _soil := PictureCard.new(SOIL_TITLE, Soil.PLOWED[Soil.RICH])


func _init() -> void:
	columns = 3
	add_theme_constant_override("h_separation", CardTabs.GAP)
	add_theme_constant_override("v_separation", CardTabs.GAP)
	_move.pressed.connect(move_pressed.emit)
	_dig.pressed.connect(dig_pressed.emit)
	_harvest.pressed.connect(harvest_pressed.emit)
	_plant.pressed.connect(plant_pressed.emit)
	_water.pressed.connect(water_pressed.emit)
	_soil.pressed.connect(soil_pressed.emit)
	for card: PictureCard in [_move, _dig, _harvest, _plant, _water, _soil]:
		add_child(card)


## Greys out the tools that have nothing to do right now.
func refresh(has_things: bool, has_growing_crops: bool, ripe: int, bare: int, dry: int, level: int, improvable: int) -> void:
	_move.set_enabled(has_things)
	_dig.set_enabled(has_growing_crops)
	_show_job(_harvest, HARVEST_ALL, level, "%d ripe" % ripe, ripe > 0)
	_show_job(_plant, PLANT_ALL, level, "%d empty" % bare, bare > 0)
	_show_job(_water, CropCare.WATER_ALL, level, "%d dry" % dry, dry > 0)
	_show_job(_soil, Soil.IDS[Soil.RICH], level, "1 plot" if improvable == 1 else "%d plots" % improvable, improvable > 0)


## A tool that works the whole farm at once, from its level on.
func _show_job(card: PictureCard, id: StringName, level: int, note: String, has_work: bool) -> void:
	if Unlocks.level_of(id) > level:
		card.set_locked(Unlocks.level_of(id))
		return
	card.set_note(note)
	card.set_enabled(has_work)
