class_name GainTechTileCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.GAIN_TECH_TILE

#=======核心属性=========
@export var tech_tile_type:Enums.TechTileType
var action_context:SourceContext = SourceContext.new()
#=======核心函数===========
func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var tile = ConfigLoader.get_tech_tile_config(tech_tile_type).name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction +"[/color]"+ " 选择获得 "+ tile+ " 科技板"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	return faction + " 获得科技板"
func _validate_logic(game:GameState)->bool:
	return ResearchSystem.validate_gain_tech_tile(
		game.get_player(player_id),
		game._research_state,
		tech_tile_type,
	)
func _execute_logic(game:GameState)->bool:
	return ResearchSystem.apply_gain_tech_tile(
		game.get_player(player_id),
		game,
		tech_tile_type,
		action_context,
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["tech_tile_type"] = tech_tile_type
	data["action_context"] = action_context.to_dict()
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	tech_tile_type = data["tech_tile_type"]
	action_context.from_dict(data["action_context"])
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.EFFECT:
		var effect_type = req["effect_type"]
		var effect_subtype = req["effect_subtype"]
		if effect_type == BaseEffectConfig.EffectType.SPECIAL_AWARD:
			match effect_subtype:
				Enums.SpecialGainType.GAIN_TECH_TILE:
					return true
	return false
