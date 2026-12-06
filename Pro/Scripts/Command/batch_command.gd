class_name BatchCommand
extends BaseCommand

const CMD_TYPE:CommandType = CommandType.BATCH

@export var commands:Array[BaseCommand]

func _init(cmds:Array[BaseCommand] = [],id:int = -1) -> void:
	commands = cmds
	command_type = CMD_TYPE
	is_main_action = false
	is_animation = false
	player_id = id
func get_log_message(game:GameState)->String:
	var messages:Array[String]
	for cmd in commands:
		if cmd.get_log_message(game)!="":
			messages.append(cmd.get_log_message(game))
	return "\n".join(messages)
func validate(game:GameState)->bool:
	var temp_state = game.duplicate(true)
	for cmd in commands:
		if not cmd.validate(temp_state):
			return false
		cmd.execute(temp_state)
	return true

func execute(game:GameState)->bool:
	for cmd in commands:
		cmd.execute(game)
	game._round_state.is_phase_triggered = true
	return true
func to_dict()->Dictionary:
	var data = super.to_dict()
	var commands_dict:Array[Dictionary]
	for cmd in commands:
		commands_dict.append(cmd.to_dict())
	data["commands"] = commands_dict
	return data
func from_dict(data:Dictionary):
	super.from_dict(data)
	for cmd_dict in data["commands"]:
		var cmd = CommandFactory.create_from_dict(cmd_dict)
		commands.append(cmd)
