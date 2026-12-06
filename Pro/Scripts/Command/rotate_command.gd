class_name RotateCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.ROTATE_SECTOR
#======核心属性=======
@export var coords:Vector2i

func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	allowed_phases = [GameState.GamePhaseType.ROTATE_SECTOR]
	is_animation = false
func get_log_message(game:GameState)->String:
	return ""
	#var sector = game._board_state._in_which_sector_map(coords)
	#return "玩家 " + str(player_id) + " 旋转" + str(sector) + " 号地图"
func _validate_logic(game:GameState)->bool:
	return MapSystem.validate_rotate_60(game._board_state,coords)
	
func _execute_logic(game:GameState)->bool:
	return MapSystem.apply_rotate_60(game._board_state,coords)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["coords"] = coords
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	coords = data["coords"]
