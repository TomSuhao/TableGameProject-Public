class_name EnterSpaceshipCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.ENTER_SPACESHIP

@export var coords:Vector2i
var action_context:SourceContext = SourceContext.new()

func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var spaceship = ConfigLoader.get_spaceship_board_config(game._action_state.spaceship_board_id).spaceship_name[game._board_state.get_tile_at_map(coords).get_spaceship()]
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction + "[/color]" + " 选择进入舰队 "+ spaceship
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var spaceship = ConfigLoader.get_spaceship_board_config(game._action_state.spaceship_board_id).spaceship_name[game._board_state.get_tile_at_map(coords).get_spaceship()]
	return faction + " 进入了舰队 "+ spaceship
func to_visual_event()->Dictionary:
	return {
		"type":"BUILD",
		"coords":coords
	}
func _validate_logic(game:GameState)->bool:
	return BuildSystem.validate_enter_spaceship(
		game.get_player(player_id),
		game._board_state,
		game._research_state,
		coords,
		action_context
	)
func _execute_logic(game:GameState)->bool:
	return BuildSystem.apply_enter_spaceship(
		game.get_player(player_id),
		game._board_state,
		game,
		coords,
		action_context
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["coords"] = coords
	data["action_context"] = action_context.to_dict()
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	coords = data["coords"]
	action_context.from_dict(data["action_context"])
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.EFFECT:
		var effect_type = req["effect_type"]
		var effect_subtype = req["effect_subtype"]
		if effect_type == BaseEffectConfig.EffectType.ACTION_ENHANCE:
			match effect_subtype:
				ActionEnhanceConfig.ActionEnhanceType.RANGE:
					return true
	return false
