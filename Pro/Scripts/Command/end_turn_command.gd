class_name EndTurnCommand
extends BaseCommand
	
const CMD_TYPE:CommandType = CommandType.END_TURN
	
func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	is_animation = false
func validate(game:GameState)->bool:
	if game._round_state.is_use_main_action:
		return true
	else:
		return false
func execute(game:GameState)->bool:
	game._round_state.is_phase_triggered = true
	return true
	
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction+"[/color]" + "结束本回合行动"
	
func from_dict(data:Dictionary):
	super.from_dict(data)
	
func to_dict()->Dictionary:
	return super.to_dict()
