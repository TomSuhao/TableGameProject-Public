extends AbilityConfig



func apply_passive_charge_addition_gain(player:PlayerState,game:GameState,building_power:int):
	if building_power == 0:
		return
	##压入特殊行动
	var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.FACTION,-1)
	var power_capacity =  ResourceSystem.calculate_power_charge_capacity(player)
	var vp_capacity = player.get_resource_count(Enums.ResourceType.VP)+1
	var charge_first = mini(building_power,power_capacity)
	charge_first = mini(charge_first,vp_capacity)
	var gain_first = mini(building_power,power_capacity+2)
	gain_first = mini(gain_first,vp_capacity)
	
	var request = PendingRequestFactory.create_faction_ability_pending_request(source_ctx,id,{"num":[charge_first,gain_first]})
	if game.get_player_pending_requests(player.player_id).size()>0:
		game.push_front_request(player.player_id,request)
	else:
		game.push_request(player.player_id,request)
			

func override_passive_charge()->bool:
	return true
