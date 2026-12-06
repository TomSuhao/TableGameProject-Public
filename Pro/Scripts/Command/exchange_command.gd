class_name ExchangeCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.EXCHANGE

@export var exchange_id:int
@export var times:int

func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = false
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var exchange = ConfigLoader.get_exchange_config(exchange_id).name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction +"[/color]" + " 选择执行快速行动 "+ exchange+ " "+str(times)+" 次"
func _validate_logic(game:GameState)->bool:
	return ResourceSystem.validate_exchange(
		game.get_player(player_id),
		exchange_id,
		times
	)
func _execute_logic(game:GameState)->bool:
	return ResourceSystem.apply_exchange_power_spend(
		game,
		game.get_player(player_id),
		exchange_id,
		times
	)
func to_dict()->Dictionary:
	var data = super.to_dict()
	data["exchange_id"] = exchange_id
	data["times"] = times
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	exchange_id = data["exchange_id"]
	times = data["times"]
