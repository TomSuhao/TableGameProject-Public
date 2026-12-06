class_name AdvanceCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.ADVANCE
#=======核心属性=======
@export var research_type:Enums.ResearchType
var action_context:SourceContext = SourceContext.new()
#======核心函数=========
func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var research = ConfigLoader.get_research_board_config(game._research_state.research_board_id).research_name[research_type]
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" +faction +"[/color]"+ " 选择升级 "+research+" 科技"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var research = ConfigLoader.get_research_board_config(game._research_state.research_board_id).research_name[research_type]
	return faction + " 升级了 "+ research+ " 科技"
func _validate_logic(game:GameState)->bool:
	return ResearchSystem.validate_advance_level(
		game.get_player(player_id),
		game._research_state,
		research_type,
		action_context,
	)
func _execute_logic(game:GameState)->bool:
	return ResearchSystem.apply_advance_level(
		game.get_player(player_id),
		game,
		research_type,
		action_context,
	)
func to_dict()->Dictionary:
	var data = super.to_dict()
	data["research_type"] = research_type
	data["action_context"] = action_context.to_dict()
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	research_type = data["research_type"]
	action_context.from_dict(data["action_context"])
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.EFFECT:
		var effect_type = req["effect_type"]
		var effect_subtype = req["effect_subtype"]
		if effect_type == BaseEffectConfig.EffectType.ACTION_ENHANCE:
			match effect_subtype:
				ActionEnhanceConfig.ActionEnhanceType.ADVANCE:
					return true
	return false
