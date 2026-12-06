extends AbilityConfig

@export var enhance_value:int

func modify_building_power(stardard_num:int,player:PlayerState,tile:Tile)->int:
	if tile.get_planet() == player.get_faction().get_home_planet():
		return stardard_num + enhance_value
	return stardard_num
