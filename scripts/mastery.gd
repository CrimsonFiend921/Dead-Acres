class_name Mastery
extends RefCounted
## The more often a crop is harvested, the better it gets: up to five stars, and each
## star brings more gold and a shorter wait. It all follows from the harvests that
## Records counts.

## Harvests for each star, for a crop that takes between 5 and 45 minutes.
const NEEDS: Array[int] = [25, 100, 300, 800, 2000]
const GOLD_BONUS := 0.04
const TIME_BONUS := 0.03
## Paid for a new star, for each star the crop has then.
const STAR_GOLD := 100


## Quick crops need more harvests, and slow ones fewer.
static func needs(crop_id: StringName, star: int) -> int:
	var seconds: float = Farm.GROW_SECONDS[crop_id]
	return roundi(NEEDS[star - 1] * (2.0 if seconds <= 300.0 else 1.0 if seconds <= 2700.0 else 0.4))


static func stars(crop_id: StringName, records: Records) -> int:
	if not Farm.GROW_SECONDS.has(crop_id):
		return 0
	var harvested := records.crop_count(crop_id)
	return range(1, NEEDS.size() + 1).filter(func(star: int) -> bool: return harvested >= needs(crop_id, star)).size()


static func bonus(crop_id: StringName, records: Records) -> float:
	return GOLD_BONUS * stars(crop_id, records)


## The part of the normal time that the crop takes.
static func time(crop_id: StringName, records: Records) -> float:
	return 1.0 - TIME_BONUS * stars(crop_id, records)


## What the stars of a crop give, in words.
static func text(of_stars: int) -> String:
	return "+%d%% gold, %d%% faster" % [roundi(GOLD_BONUS * 100.0) * of_stars, roundi(TIME_BONUS * 100.0) * of_stars]
