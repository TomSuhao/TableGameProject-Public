class_name FactionCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.CHOOSE_FACTION

@export var faction_type:Enums.FactionType

func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.CHOOSE_FACTION]
	is_animation = false
func get_log_message(game:GameState)->String:
	var faction = ConfigLoader.get_faction_config(faction_type).name
	var color =  ConfigLoader.get_faction_config(faction_type).get_faction_color().to_html(false)
	return "玩家 "+str(player_id) + " 选择种族 "+ "[color=#"+color+"]" +faction + "[/color]"
func _validate_logic(game:GameState)->bool:
	return FactionSystem.validate_faction(
		game.get_player(player_id),
		game,
		faction_type
	)
func _execute_logic(game:GameState)->bool:
	return FactionSystem.apply_faction(
		game.get_player(player_id),
		game,
		faction_type	
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["faction_type"] = faction_type
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	faction_type = data["faction_type"]
