extends Node
#=========枚举==========
enum SaveMode{
	SAVE,
	REPLAY,
}
#=========常数===========
const CURRENT_GAME_VERSION = 0.11
const SAVE_DIR = "user://Pro/Save/"
const REPLAY_DIR = "user://Pro/Replay/"
const EXTENSION =".save"
const REPLAY_EXTENSION = ".replay"
#========核心属性========

#=========虚函数========
func _ready() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	if not DirAccess.dir_exists_absolute(REPLAY_DIR):
		DirAccess.make_dir_recursive_absolute(REPLAY_DIR)
func save_game(save_name:String,initial_state_dict:Dictionary,command_history:Array[Dictionary],current_state,save_mode:SaveMode):
	var save_path
	if save_mode == SaveMode.SAVE:
		save_path = SAVE_DIR + save_name + EXTENSION
	elif save_mode == SaveMode.REPLAY:
		save_path = REPLAY_DIR + save_name + REPLAY_EXTENSION
	var save_data = {
		"data_version":load_total_version()["data_version"],
		"timestamp":Time.get_datetime_string_from_system(),
		"initial_state":initial_state_dict,
		"command_history":command_history,
		"latest_state":current_state.to_dict()
	}
	
	var file = FileAccess.open(save_path,FileAccess.WRITE)
	if file == null:
		return
	
	file.store_string(var_to_str(save_data))
	#file.store_var(save_data)#二进制存储
	file.close()
func load_game(save_name:String,save_mode:SaveMode)->Dictionary:
	var save_path
	if save_mode == SaveMode.SAVE:
		save_path = SAVE_DIR + save_name + EXTENSION
	elif save_mode == SaveMode.REPLAY:
		save_path = REPLAY_DIR + save_name + REPLAY_EXTENSION
	if not FileAccess.file_exists(save_path):
		return {}
	
	var file = FileAccess.open(save_path,FileAccess.READ)
	var text_string = file.get_as_text()
	var save_data = str_to_var(text_string)
	#var save_data = file.get_var()#二进制读取
	file.close()
	
	if save_data["data_version"] < load_total_version()["min_compatible_data_version"]:
		return {}
	if save_data == null:
		return {}
	
	return save_data
func get_save_list(save_mode:SaveMode)->Array[String]:
	var save_dir
	var extension
	if save_mode == SaveMode.SAVE:
		save_dir = SAVE_DIR
		extension = EXTENSION
	elif save_mode == SaveMode.REPLAY:
		save_dir = REPLAY_DIR
		extension = REPLAY_EXTENSION
	
	var saves:Array[String]
	var dir = DirAccess.open(save_dir)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(extension):
				saves.append(file_name.replace(extension,""))
				file_name = dir.get_next()
			else:
				file_name = dir.get_next()
	return saves
func clear_save_file(save_mode:SaveMode):
	var save_dir
	var extension
	if save_mode == SaveMode.SAVE:
		save_dir = SAVE_DIR
		extension = EXTENSION
	elif save_mode == SaveMode.REPLAY:
		save_dir = REPLAY_DIR
		extension = REPLAY_EXTENSION
	var dir = DirAccess.open(save_dir)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(extension):
				dir.remove(file_name)
				file_name = dir.get_next()
			else:
				file_name = dir.get_next()
func load_local_version()->float:
	var file = FileAccess.open("res://version.json",FileAccess.READ)
	if file:
		var json_text = file.get_as_text()
		var json_data = JSON.parse_string(json_text)
		file.close()
		return json_data.app_version
		
	return 0.0
func load_total_version()->Dictionary:
	var file = FileAccess.open("res://version.json",FileAccess.READ)
	if file:
		var json_text = file.get_as_text()
		var json_data = JSON.parse_string(json_text)
		file.close()
		return json_data
	return {}
