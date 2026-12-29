class_name Seasons
extends RefCounted
## The seasons, by the date on the phone.

const BY_MONTH: Array[StringName] = [&"winter", &"winter", &"spring", &"spring", &"spring", &"summer",
	&"summer", &"summer", &"autumn", &"autumn", &"autumn", &"winter"]

## For tests: this season, whatever the date is.
static var forced: StringName = &""


static func now() -> StringName:
	return at(Time.get_unix_time_from_system())


static func at(time: float) -> StringName:
	if not forced.is_empty():
		return forced
	var local: float = time + Time.get_time_zone_from_system()["bias"] * 60.0
	return BY_MONTH[Time.get_datetime_dict_from_unix_time(int(local))["month"] - 1]
