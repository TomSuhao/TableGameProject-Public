extends AbilityConfig

func override_place_miner_occupy(player:PlayerState,tile:Tile)->bool:
	if tile._buildings.size()==1 and not tile.has_owner_building(player.player_id):
		return true
	return false
