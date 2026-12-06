class_name FederationCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.FEDERATION

@export var federations:Array[Vector2i]

func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" +faction +"[/color]"+ " 宣布联邦"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	return faction + " 宣布联邦"
func _validate_logic(game:GameState)->bool:
	return FederationSystem.validate_federation(
		game.get_player(player_id),
		game._board_state,
		federations
	)
func _execute_logic(game:GameState)->bool:
	return FederationSystem.apply_federation(
		game.get_player(player_id),
		game,
		federations
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["federations"] = federations
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	federations = data["federations"]
