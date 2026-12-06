extends AbilityConfig

@export var spaceship:Enums.SpaceshipType

func on_unlock(player:PlayerState,game:GameState):
	player.enter_spaceship(spaceship)
	game._action_state.enter_spaceship(spaceship,player.player_id)
