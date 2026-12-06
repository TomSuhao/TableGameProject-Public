extends AbilityConfig

@export var action:ActionConfig

func on_unlock(player:PlayerState,game:GameState):
	player.gain_action(action.action_type)
