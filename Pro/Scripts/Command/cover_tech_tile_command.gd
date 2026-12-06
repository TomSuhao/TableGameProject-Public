class_name CoverTechTileCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.COVER_TECH_TILE

@export var tech_tile_type:Enums.TechTileType

func _set_up():
	command_type = CMD_TYPE
	is_main_action = false
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var tile = ConfigLoader.get_tech_tile_config(tech_tile_type).name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction +"[/color]"+ " 选择覆盖 "+ tile+ " 科技板"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	return faction + " 覆盖了科技板"
func _validate_logic(game:GameState)->bool:
	return ResearchSystem.validate_cover_tech_tile(
		game.get_player(player_id),
		tech_tile_type
	)
func _execute_logic(game:GameState)->bool:
	return ResearchSystem.apply_cover_tech_tile(
		game.get_player(player_id),
		game,
		tech_tile_type
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["tech_tile_type"] = tech_tile_type
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	tech_tile_type = data["tech_tile_type"]
func _validate_request_match(req:Dictionary)->bool:
	var pending_request_type = req["request_type"]
	if  pending_request_type == PendingRequestFactory.PendingRequestType.COVER_TECH_TILE:
		return true
	return false
