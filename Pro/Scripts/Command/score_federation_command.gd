class_name ScoreFederationCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.SOCRE_FEDERATION

@export var federation_type:Enums.FederationType
var action_context:SourceContext = SourceContext.new()

func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var federation = ConfigLoader.get_federation_config(federation_type).name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction +"[/color]"+ " 选择重新获得 "+ federation+ " 联邦标记奖励"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	return faction + " 重新获得联邦标记奖励"
func _validate_logic(game:GameState)->bool:
	return FederationSystem.validate_score_federation(
		game.get_player(player_id),
		federation_type,
	)
func _execute_logic(game:GameState)->bool:
	return FederationSystem.apply_score_federation(
		game.get_player(player_id),
		game,
		federation_type,
		action_context
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["federation_type"] = federation_type
	data["action_context"] = action_context.to_dict()
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	federation_type = data["federation_type"]
	action_context.from_dict(data["action_context"])
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.EFFECT:
		var effect_type = req["effect_type"]
		var effect_subtype = req["effect_subtype"]
		if effect_type == BaseEffectConfig.EffectType.SPECIAL_AWARD:
			match effect_subtype:
				Enums.SpecialGainType.SCORE_FEDERATION:
					return true
	return false
