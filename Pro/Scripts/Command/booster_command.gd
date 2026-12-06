class_name BoosterCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.CHOOSE_BOOSTER

@export var booster_type:Enums.BoosterType
func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.CHOOSE_BOOSTER]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var booster = ConfigLoader.get_booster_config(booster_type).name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction +"[/color]"+ " 选择 "+booster+" 助推板"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	return faction + " 选择了助推板"
func _validate_logic(game:GameState)->bool:
	return ActionSystem.validate_choose_booster(
		game._round_state,
		booster_type
	)
func _execute_logic(game:GameState)->bool:
	return ActionSystem.apply_choose_booster(
		game.get_player(player_id),
		game,
		booster_type,
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["booster_type"] = booster_type
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	booster_type = data["booster_type"]
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.CHOOSE_BOOSTER:
		return true
	return false
