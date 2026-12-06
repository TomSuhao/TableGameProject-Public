class_name ConfirmMapCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.CONFIRM_MAP

func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.ROTATE_SECTOR]
	is_animation = false
func _validate_logic(game:GameState)->bool:
	return MapSystem.validate_confirm_map(game._board_state)
func _execute_logic(game:GameState)->bool:
	return MapSystem.apply_confirm_map(game)
func to_dict()->Dictionary:
	var data = super.to_dict()
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
