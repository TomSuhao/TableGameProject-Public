class_name PlaceBuildingCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.PLACE_BUILDING

@export var coords:Vector2i

func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.PLACE_BUILDING]
	is_animation = false
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" +faction +"[/color]"+ " 选择在 "+ str(coords)+ " 放置初始建筑"
func _validate_logic(game:GameState)->bool:
	return BuildSystem.validate_place_building(
		game.get_player(player_id),
		game._board_state,
		coords
	)
func to_visual_event()->Dictionary:
	return {
		"type":"BUILD",
		"coords":coords
	}
func _execute_logic(game:GameState)->bool:
	return BuildSystem.apply_place_building(
		game.get_player(player_id),
		game,
		coords
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["coords"] = coords
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	coords = data["coords"]
