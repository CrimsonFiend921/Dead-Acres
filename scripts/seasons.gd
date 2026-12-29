class_name Seasons
extends RefCounted
## The seasons, by the date on the phone.

const BY_MONTH: Array[StringName] = [&"winter", &"winter", &"spring", &"spring", &"spring", &"summer",
	&"summer", &"summer", &"autumn", &"autumn", &"autumn", &"winter"]

## Each season has a crop that is sold only then.
const CROPS: Dictionary[StringName, StringName] = {
	&"spring": &"strawberry", &"summer": &"melon", &"autumn": &"grapes", &"winter": &"frost_cabbage",
}

## For tests: this season, whatever the date is.
static var forced: StringName = &""


static func now() -> StringName:
	return at(Time.get_unix_time_from_system())


static func at(time: float) -> StringName:
	if not forced.is_empty():
		return forced
	var local: float = time + Time.get_time_zone_from_system()["bias"] * 60.0
	return BY_MONTH[Time.get_datetime_dict_from_unix_time(int(local))["month"] - 1]


## Whether the Store sells this crop now. Most crops belong to no season.
static func sells(crop_id: StringName) -> bool:
	return not CROPS.values().has(crop_id) or CROPS[now()] == crop_id
