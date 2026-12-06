class_name ArtifactCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.ARTIFACT

@export var artifact_type:Enums.ArtifactType
func _set_up():
	command_type = CMD_TYPE
	is_main_action = true
	allowed_phases = [GameState.GamePhaseType.GAME_ROUND]
	is_animation = true
func get_log_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	var artifact = ConfigLoader.get_artifact_config(artifact_type).name
	var color = game.get_player(player_id).get_faction().get_faction_color().to_html(false)
	return "[color=#"+color+"]" + faction +"[/color]"+ " 选择 "+artifact+" 圣物"
func get_brief_message(game:GameState)->String:
	var faction = game.get_player(player_id).get_faction().name
	return faction + " 选择了圣物"
func _validate_logic(game:GameState)->bool:
	return ActionSystem.validate_artifact(
		game.get_player(player_id),
		game._action_state,
		artifact_type
	)
	
func _execute_logic(game:GameState)->bool:
	return ActionSystem.apply_artifact(
		game.get_player(player_id),
		game,
		artifact_type
	)

func to_dict()->Dictionary:
	var data = super.to_dict()
	data["artifact_type"] = artifact_type
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	artifact_type = data["artifact_type"]
	
