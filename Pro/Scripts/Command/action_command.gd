class_name ActionCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.ACTION

@export var action_type:Enums.ActionType

func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var action = ConfigLoader.get_action_config(action_type).name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction+"[/color]" + " 选择执行 "+action+" 行动"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	if ConfigLoader.get_action_config(action_type).is_qic_action:
		return faction + " 执行了QIC行动"
	elif ConfigLoader.get_action_config(action_type).action_area == Enums.ActionArea.PUBLIC:
		return faction + " 执行了公共行动"
	elif ConfigLoader.get_action_config(action_type).action_area == Enums.ActionArea.SPACESHIP:
		return faction + " 执行了舰队行动"
	else:
		return faction + " 执行了个人行动"
func _validate_logic(game:GameState)->bool:
	return ActionSystem.validate_action(
		game.get_player(player_id),
		game._action_state,
		action_type
	)
func _execute_logic(game:GameState)->bool:
	return ActionSystem.apply_action_power_spend(
		game.get_player(player_id),
		game,
		action_type
	)
func to_dict()->Dictionary:
	var data = super.to_dict()
	data["action_type"] = action_type
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	action_type = data["action_type"]
