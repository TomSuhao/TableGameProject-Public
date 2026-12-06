extends AbilityConfig

@export var actions:Array[Enums.ActionType]

func on_round_phase(round_phase:RoundState.RoundPhaseType,player:PlayerState,game:GameState):
	if round_phase == RoundState.RoundPhaseType.BEGIN:
		var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.FACTION,-1)
		var avaliable_action:Array[Enums.ActionType]
		if game._round_state.current_round<=3:
			for i in range(0,3):
				if player.faction_state[actions[i]]:
					avaliable_action.append(actions[i])
		else:
			for i in range(3,6):
				if player.faction_state[actions[i]]:
					avaliable_action.append(actions[i])
		var request = PendingRequestFactory.create_faction_ability_pending_request(source_ctx,id,{"action":avaliable_action})
		game.push_request(player.player_id,request)

func on_unlock(player:PlayerState,game:GameState):
	for action in actions:	
		player.faction_state[action] = true
