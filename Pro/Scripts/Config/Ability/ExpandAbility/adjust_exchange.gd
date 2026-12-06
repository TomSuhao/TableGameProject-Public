extends AbilityConfig

@export var add_exchange:Array[int]
@export var remove_exchange:Array[int]

func on_unlock(player:PlayerState,game:GameState):
	for exchange_id in add_exchange:
		player.add_exchange(exchange_id)
	for exchange_id in remove_exchange:
		player.remove_exchange(exchange_id)
	
