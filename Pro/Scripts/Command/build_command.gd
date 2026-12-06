class_name BuildCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.BUILD
#========核心属性===========
@export var map_coords: Vector2i
@export var building_type:Enums.BuildingType
var action_context:SourceContext = SourceContext.new()
#=========核心函数============
func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var building = ConfigLoader.get_building_config(building_type).name
	if building_type == Enums.BuildingType.ACADEMIES_RIGHT:
		building +="2"
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" +faction +"[/color]"+ "选择在 "+ str(map_coords)+ " 建造 " + building
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var building = ConfigLoader.get_building_config(building_type).name
	return faction + " 建造了 "+ building
func to_visual_event()->Dictionary:
	return {
		"type":"BUILD",
		"coords":map_coords
	}
func _validate_logic(game:GameState)->bool:
	return BuildSystem.validate_build(
		game._players[player_id],
		game._board_state,
		game._research_state,
		building_type,
		map_coords,
		action_context
		)
func _execute_logic(game:GameState)->bool:
	return BuildSystem.apply_build(
		game._players[player_id],
		game._board_state,
		game,
		building_type,
		map_coords,
		action_context
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["map_coords"] = map_coords
	data["building_type"] = building_type
	data["action_context"] = action_context.to_dict()
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	map_coords = data["map_coords"]
	building_type = data["building_type"]
	action_context.from_dict(data["action_context"])
	
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.EFFECT:
		var effect_type = req["effect_type"]
		var effect_subtype = req["effect_subtype"]
		if effect_type == BaseEffectConfig.EffectType.ACTION_ENHANCE:
			match effect_subtype:
				ActionEnhanceConfig.ActionEnhanceType.TERRA:
					return true
				ActionEnhanceConfig.ActionEnhanceType.RANGE:
					return true
				ActionEnhanceConfig.ActionEnhanceType.FAST_GAIA:
					return true
				ActionEnhanceConfig.ActionEnhanceType.UPGRADE:
					return true
		if effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
			return true
	return false
