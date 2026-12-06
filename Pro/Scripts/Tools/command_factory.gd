class_name CommandFactory

#===========常数=============
const COMMAND_MAP:Dictionary[BaseCommand.CommandType,Script]={
	BaseCommand.CommandType.ACTION:preload("res://Pro/Scripts/Command/action_command.gd"),
	BaseCommand.CommandType.ADVANCE:preload("res://Pro/Scripts/Command/advance_command.gd"),
	BaseCommand.CommandType.ARTIFACT:preload("res://Pro/Scripts/Command/artifact_command.gd"),
	BaseCommand.CommandType.BATCH:preload("res://Pro/Scripts/Command/batch_command.gd"),
	BaseCommand.CommandType.CHOOSE_BOOSTER:preload("res://Pro/Scripts/Command/booster_command.gd"),
	BaseCommand.CommandType.BUILD:preload("res://Pro/Scripts/Command/build_command.gd"),
	BaseCommand.CommandType.COVER_TECH_TILE:preload("res://Pro/Scripts/Command/cover_tech_tile_command.gd"),
	BaseCommand.CommandType.CONFIRM_MAP:preload("res://Pro/Scripts/Command/confirm_map_command.gd"),
	BaseCommand.CommandType.ENTER_SPACESHIP:preload("res://Pro/Scripts/Command/enter_spaceship_command.gd"),
	BaseCommand.CommandType.EXCHANGE:preload("res://Pro/Scripts/Command/exchange_command.gd"),
	BaseCommand.CommandType.CHOOSE_FACTION:preload("res://Pro/Scripts/Command/faction_command.gd"),
	BaseCommand.CommandType.FEDERATION:preload("res://Pro/Scripts/Command/federation_command.gd"),
	BaseCommand.CommandType.GAIN_FEDERATION:preload("res://Pro/Scripts/Command/gain_federation_command.gd"),
	BaseCommand.CommandType.PASSIVE_POWER:preload("res://Pro/Scripts/Command/passive_charge_command.gd"),
	BaseCommand.CommandType.GAIN_TECH_TILE:preload("res://Pro/Scripts/Command/gain_tech_tile_command.gd"),
	BaseCommand.CommandType.PASS_ROUND:preload("res://Pro/Scripts/Command/pass_command.gd"),
	BaseCommand.CommandType.PLACE_BUILDING:preload("res://Pro/Scripts/Command/place_building_command.gd"),
	BaseCommand.CommandType.CHOOSE_POWER_INCOME:preload("res://Pro/Scripts/Command/power_income_command.gd"),
	BaseCommand.CommandType.ROTATE_SECTOR:preload("res://Pro/Scripts/Command/rotate_command.gd"),
	BaseCommand.CommandType.SOCRE_FEDERATION:preload("res://Pro/Scripts/Command/score_federation_command.gd"),
	BaseCommand.CommandType.SPECIAL_ACTION:preload("res://Pro/Scripts/Command/special_action_command.gd"),
	BaseCommand.CommandType.END_TURN:preload("res://Pro/Scripts/Command/end_turn_command.gd"),
	
}
static func create_from_dict(data:Dictionary)->BaseCommand:
	if not data.has("command_type"):
		return null
	var command_type = data["command_type"]
	
	if not COMMAND_MAP.has(command_type):
		return null
	
	var script:Script = COMMAND_MAP[command_type]
	var cmd:BaseCommand = script.new() as BaseCommand
	if cmd == null:
		return null
	
	cmd.from_dict(data)
	return cmd
static func create_command_array(cmd:BaseCommand)->Array[BaseCommand]:
	var array:Array[BaseCommand]
	if cmd.command_type == BaseCommand.CommandType.BATCH:
		cmd = cmd as BatchCommand
		for c in cmd.commands:
			array.append(c)
	else:
		array.append(cmd)
	return array
