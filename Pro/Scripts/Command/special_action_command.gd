class_name SpecialActionCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.SPECIAL_ACTION

@export var request:Dictionary
@export var params:Dictionary
func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" +faction +"[/color]"+ " 选择执行种族特殊能力"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	return faction + " 执行了种族特殊能力"
func to_visual_event()->Dictionary:
	if not  params.get("coords") == null:
		return {
			"type":"BUILD",
			"coords":params["coords"]
		}
	return {}
func is_ignore_undo()->bool:
	var pending_request_type = request["request_type"]
	if pending_request_type == PendingRequestFactory.PendingRequestType.FACTION_ABILITY:
		if request["ability_id"] == 45:
			return true
	return false
func _validate_logic(game:GameState)->bool:
	return SpecialActionSystem.validate_special_action(
		game.get_player(player_id),
		game,
		request,
		params
	)
func _execute_logic(game:GameState)->bool:
	return SpecialActionSystem.apply_special_action(
		game.get_player(player_id),
		game,
		request,
		params
	)
func to_dict()->Dictionary:
	var data = super.to_dict()
	data["params"] = params
	data["request"] = request
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	params = data["params"]
	request = data["request"]
func _validate_request_match(req:Dictionary)->bool:
	if request.get("request_type") == null:
		return false
	var pending_request_type = req["request_type"]
	if  pending_request_type == request["request_type"]:
		if pending_request_type == PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
			return req["special_action_type"] == request["special_action_type"]
		if pending_request_type == PendingRequestFactory.PendingRequestType.FACTION_ABILITY:
			return req["ability_id"] == request["ability_id"]
	return false
func is_animation_command()->bool:
	if request.get("request_type") == null:
		return false
	if request["request_type"] == PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
		return true
	else:
		return false
	
