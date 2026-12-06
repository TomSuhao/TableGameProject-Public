extends Node
enum GameMode{
	LOCAL,
	ONLINE,
	REPLAY,
	TEST
}
enum AgentType{
	AI,
	ONLINE,
	LOCAL,
}
enum UIType{
	PC,
	MOBILE,
	PAD
}
const SAVE_DIR = "user://Pro/User/"
#--------玩家配置-----------
var player_name:String = "player"
var player_id:int = -1
var game_ui_type:UIType
var session_token:String = ""
#--------游戏配置----------
var current_mode:GameMode = GameMode.ONLINE
var players_info:Array[Dictionary]##"seat_id","player_name","agent_type"
var is_game_started:bool = false

func _ready() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	load_player_name()
	load_token()
	
	if OS.has_feature("mobile"):
		game_ui_type = UIType.MOBILE
		if get_screen_ratio()<1.65:
			game_ui_type = UIType.PAD
	elif OS.has_feature("web"):
		var user_agent = JavaScriptBridge.eval("window.navigator.userAgent")
		
		user_agent = user_agent.to_lower()
		if "mobile" in user_agent or "android" in user_agent or "iphone" in user_agent:
			game_ui_type = UIType.MOBILE
			if get_screen_ratio()<1.65:
				game_ui_type = UIType.PAD
		else :
			game_ui_type = UIType.PC
	else :
		game_ui_type = UIType.PC
	apply_display_profile()
func apply_display_profile() -> void:
	var root := get_tree().root
	var size := root.size
	var is_portrait := size.y > size.x

	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_factor = 1.0
	#手机竖屏尺寸 939,1664
	#手机横屏尺寸 1613，745
	#ipad尺寸 1728，1080
	if game_ui_type == UIType.MOBILE and is_portrait:
		root.content_scale_size = Vector2i(939, 1664)
	elif game_ui_type == UIType.MOBILE and !is_portrait:
		root.content_scale_size = Vector2i(1613, 745)
	elif game_ui_type == UIType.PAD:
		root.content_scale_size = Vector2i(1728, 1080)
	else:
		root.content_scale_size = Vector2i(1920, 1080)
func _is_portrait() -> bool:
	var viewport_size = get_tree().root.size
	return viewport_size.y > viewport_size.x
func game_reset():
	current_mode = GameMode.ONLINE
	is_game_started = false
	players_info.clear()
	player_id = -1

func load_player_name():
	if not FileAccess.file_exists(SAVE_DIR+"user.json"):
		var file = FileAccess.open("res://user.json",FileAccess.READ)
		if file:
			var json_text = file.get_as_text()
			var json_data = JSON.parse_string(json_text)
			SessionData.player_name = json_data.name
			file.close()
	else:
		var file = FileAccess.open(SAVE_DIR+"user.json",FileAccess.READ)
		if file:
			var json_text = file.get_as_text()
			var json_data = JSON.parse_string(json_text)
			SessionData.player_name = json_data.name
			file.close()
func write_player_name(p_name:String):
	var file = FileAccess.open(SAVE_DIR+"user.json",FileAccess.WRITE)
	if file:
		var name_dict:Dictionary = {"name":p_name}
		var new_json = JSON.stringify(name_dict,"\t")
		file.store_string(new_json)
		file.close()

func load_latest_room_id()->int:
	if FileAccess.file_exists(SAVE_DIR+"room.json"):
		var file = FileAccess.open(SAVE_DIR+"room.json",FileAccess.READ)
		if file:
			var json_text = file.get_as_text()
			var json_data = JSON.parse_string(json_text)
			file.close()
			return json_data.room_id
		return 0
	else:
		return 0
			

func write_latest_room_id(r_id:int):
	var file = FileAccess.open(SAVE_DIR+"room.json",FileAccess.WRITE)
	if file:
		var room_dict:Dictionary = {"room_id":r_id}
		var new_json = JSON.stringify(room_dict,"\t")
		file.store_string(new_json)
		file.close()
func get_screen_ratio()->float:
	var screen_size = DisplayServer.screen_get_size()
	var width = screen_size.x
	var height = screen_size.y
	
	var long_edge:float = max(width,height)
	var short_edge:float = min(width,height)
	return long_edge/short_edge
func load_token():
	if FileAccess.file_exists(SAVE_DIR+"token.json"):
		var file = FileAccess.open(SAVE_DIR+"token.json",FileAccess.READ)
		if file:
			var json_text = file.get_as_text()
			var json_data = JSON.parse_string(json_text)
			SessionData.session_token = json_data.token
			file.close()
	if session_token == "":
		session_token = generate_secure_token()
		save_token(session_token)
	
func save_token(token:String):
	var file = FileAccess.open(SAVE_DIR+"token.json",FileAccess.WRITE)
	if file:
		var token_dict:Dictionary = {"token":token}
		var new_json = JSON.stringify(token_dict,"\t")
		file.store_string(new_json)
		file.close()
func generate_secure_token()->String:
	var crypto = Crypto.new()
	var random_bytes = crypto.generate_random_bytes(16)
	return random_bytes.hex_encode()
	
