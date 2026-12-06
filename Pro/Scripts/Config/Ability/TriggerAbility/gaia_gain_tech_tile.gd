extends AbilityConfig

@export var power_cost_per_tile:int 

func on_round_phase(round_phase:RoundState.RoundPhaseType,player:PlayerState,game:GameState):
	if round_phase == RoundState.RoundPhaseType.GAIA:
		var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.FACTION,-1)
		var max_num:int = Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER_GAIA)) /power_cost_per_tile
		if max_num>0:
			var request = PendingRequestFactory.create_faction_ability_pending_request(source_ctx,id,{"num":max_num})
			game.push_request(player.player_id,request)

func override_special_round_phase(player:PlayerState,round_phase:RoundState.RoundPhaseType)->bool:
	if round_phase == RoundState.RoundPhaseType.GAIA:
		var max_num:int = Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER_GAIA)) /power_cost_per_tile
		if max_num>0:
			return true
	return false
