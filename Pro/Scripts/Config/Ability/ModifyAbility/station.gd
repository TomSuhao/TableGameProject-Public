
extends AbilityConfig

@export var power_value:int

func modify_satellite_value(standard_num:int)->int:
	return power_value
func override_satellite_navi_point()->bool:
	return true
