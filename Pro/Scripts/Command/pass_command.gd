class_name PassCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.PASS_ROUND

func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = false
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction +"[/color]"+ " 选择跳过回合"
func _validate_logic(game:GameState)->bool:
	return PhaseSystem.validate_player_pass(
		game.get_player(player_id),
		game._round_state
	)
func _execute_logic(game:GameState)->bool:
	return PhaseSystem.apply_player_pass(
		game.get_player(player_id),
		game
	)
func to_dict()->Dictionary:
	var data = super.to_dict()
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
