class_name PassiveChargeCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.PASSIVE_POWER

@export var accept:bool
@export var num:int
@export var special_power:bool = true
func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	is_animation = false
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var accept_str:String
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	if accept:
		accept_str = " 选择"
	else:
		return ""
	var spend_str = ""
	if num>1:
		spend_str = "-" + str(num-1) + "vp"
	if num<1:
		return ""
	return "[color=#"+color+"]" + faction +"[/color]"+ accept_str + " 吸魔 " + str(num)+"↑"+spend_str
func _validate_logic(game:GameState)->bool:
	return ResourceSystem.validate_passive_charge(
		game.get_player(player_id),
		game,
		accept
	)
func is_ignore_undo()->bool:
	return true
func _execute_logic(game:GameState)->bool:
	return  ResourceSystem.apply_passive_charge(
		game.get_player(player_id),
		game,
		accept
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["accept"] = accept
	data["num"] = num
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	accept = data["accept"]
	num = data["num"]
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.PASSIVE_CHARGE:
		return true
	return false
