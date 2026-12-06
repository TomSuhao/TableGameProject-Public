class_name PowerIncomeCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.CHOOSE_POWER_INCOME

@export var order:Array[int]

func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	is_animation = false
func _validate_logic(game:GameState)->bool:
	return ResourceSystem.validate_power_income(
		game.get_player(player_id),
		game,
		order
	)

func _execute_logic(game:GameState)->bool:
	return ResourceSystem.apply_power_income(
		game.get_player(player_id),
		game,
		order
	)
func is_ignore_undo()->bool:
	return true
func to_dict()->Dictionary:
	var data = super.to_dict()
	data["order"] = order
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	order = data["order"]
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.POWER_INCOME:
		return true
	return false
