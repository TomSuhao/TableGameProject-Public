extends AbilityConfig

@export var ability:AbilityConfig

func on_unlock(player:PlayerState,game:GameState):
	player.remove_ability(ability.id)
