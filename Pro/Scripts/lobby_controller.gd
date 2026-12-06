extends Control
#========常数========

@onready var player_name: LineEdit = $HBoxContainer/VBoxContainer/player_name
@onready var ip_adress: LineEdit = $HBoxContainer/VBoxContainer/ip_adress
@onready var room: VBoxContainer = $HBoxContainer/Panel/Room
@onready var steam_room: ItemList = $HBoxContainer/VBoxContainer2/steam_room
@onready var faction_stats_ui: FactionStatsUI = $FactionStatsUI

#=======核心属性============
var lobby_array:Array[int]
#var lobby_to_name:Dictionary[int,String]
#========核心函数==========
#------虚函数--------
func _ready() -> void:
	MultiplayerManager.lobby_players_update.connect(_on_lobby_updated)
	MultiplayerManager.host_disconnect.connect(_on_host_disconnected)
	MultiplayerManager.lobby_list_update.connect(_on_steam_lobby_update)
	MultiplayerManager.room_list_update.connect(_on_server_room_update)
	player_name.text = SessionData.player_name
	ip_adress.text = ServerManager.server_ip
	if SessionData.game_ui_type == SessionData.UIType.MOBILE and SessionData._is_portrait():
		get_tree().root.content_scale_factor = 1.25
func _on_lobby_updated(players_info:Array[Dictionary]):
	for child in room.get_children():
		child.queue_free()
	var room_label = Label.new()
	room_label.text = "房间"
	room_label.set_custom_minimum_size(Vector2(200,50))
	room_label.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
	room_label.set_vertical_alignment(VERTICAL_ALIGNMENT_CENTER)
	room.add_child(room_label)
	for info in players_info:
		var label = Label.new()
		label.text = "Seat:" + str(info["seat_id"]) + "  " + info["player_name"]
		label.set_custom_minimum_size(Vector2(200,50))
		label.set_vertical_alignment(VERTICAL_ALIGNMENT_CENTER)
		if info["player_name"] == SessionData.player_name:
			label.modulate = Color.YELLOW
		room.add_child(label)

func _on_host_button_down() -> void:
	var my_name = player_name.text
	if my_name.is_empty():
		my_name = "Host"
	SessionData.player_name = my_name
	if not MultiplayerManager.host_game(ServerManager.PORT):
		_on_lobby_updated([])
func _on_join_button_down() -> void:
	var my_name = player_name.text
	var ip = ip_adress.text
	ServerManager.server_ip = ip
	if my_name.is_empty():
		my_name = "Guest"
	SessionData.player_name = my_name
	if not MultiplayerManager.join_game(ip,ServerManager.PORT):
		_on_lobby_updated([])
##联机游戏开始
func _on_start_button_down() -> void:
	if MultiplayerManager.peer_to_player.size()==0:
		return
	if multiplayer.is_server():
		SessionData.is_game_started = true
		##设置游戏配置
		SessionData.current_mode = SessionData.GameMode.ONLINE
		_client_prepare_game.rpc()
		_transition_to_main_game.rpc()
	if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
		MultiplayerManager.start_game()
@rpc("authority","call_remote","reliable")
func _client_prepare_game():
	SessionData.is_game_started = true
	SessionData.current_mode = SessionData.GameMode.ONLINE
@rpc("authority","call_local","reliable")
func _transition_to_main_game():
	Events.scene_change_request.emit(SceneManager.SceneType.GAME)

func _on_leave_button_down() -> void:
	if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
		MultiplayerManager.leave_server_room()
	else:
		MultiplayerManager.disconnect_from_network()
	_on_lobby_updated([])

func _on_host_disconnected():
	SessionData.game_reset()
	_on_lobby_updated([])

##本地游戏开始
func _on_local_start_button_down() -> void:
	MultiplayerManager.disconnect_from_network()
	##设置游戏配置
	SessionData.player_id = 0
	SessionData.is_game_started = true
	SessionData.current_mode = SessionData.GameMode.LOCAL
	##玩家选择热坐和ai决定
	var player_context:Dictionary
	player_context["agent_type"] = SessionData.AgentType.LOCAL
	player_context["player_name"] = SessionData.player_name
	player_context["seat_id"]= SessionData.player_id
	SessionData.players_info.append(player_context)
	_transition_to_main_game()

func _on_steam_lobby_update(lobbies:Array):
	steam_room.clear()
	#lobby_to_name.clear()
	lobby_array.clear()
	for lobby in lobbies:
		steam_room.add_item(lobby["name"])
		lobby_array.append(lobby["id"])
		#lobby_to_name[lobby["id"]] = lobby["name"]
func _on_server_room_update(rooms:Array):
	steam_room.clear()
	lobby_array.clear()
	for room_data in rooms:
		steam_room.add_item(room_data["host_name"]+"的房间"+" ("+ str(room_data["room_id"])+")")
		lobby_array.append(room_data["room_id"])

func _on_steam_host_button_down() -> void:
	SessionData.player_name = SteamManager.steam_name
	MultiplayerManager.host_steam_lobby()

func _on_steam_find_button_down() -> void:
	SessionData.player_name = SteamManager.steam_name
	MultiplayerManager.find_steam_lobby()

func _on_steam_room_item_activated(index: int) -> void:
	print("进入房间 ",index)
	var lobby_id = lobby_array[index]
	if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.STEAM:
		MultiplayerManager.join_steam_lobby(lobby_id)
	elif MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
		SessionData.player_name = player_name.text
		SessionData.write_player_name(SessionData.player_name)
		MultiplayerManager.join_server_lobby(lobby_id)

func _on_steam_room_item_clicked(index: int, at_position: Vector2, mouse_button_index: int) -> void:
	if OS.has_feature("web") and SessionData.game_ui_type != SessionData.UIType.PC:
		_on_steam_room_item_activated(index)

func _on_button_button_down() -> void:
	#MultiplayerManager.disconnect_from_network()
	#var player_context:Dictionary
	#SessionData.player_id = -1
	#SessionData.is_game_started = true
	#SessionData.current_mode = SessionData.GameMode.TEST
	#for i in 4:
		#player_context["agent_type"] = SessionData.AgentType.AI
		#player_context["player_name"] = "AI "+str(i)
		#player_context["seat_id"]= i
		#SessionData.players_info.append(player_context)
	#_transition_to_main_game()
	var trainer =  SandboxTrainer.new()
	add_child(trainer)
		
func _on_button_faction_stats_button_down() -> void:
	faction_stats_ui.visible = !faction_stats_ui.visible
	if faction_stats_ui.visible:
		faction_stats_ui.display()

func _on_server_host_button_down() -> void:
	SessionData.player_name = player_name.text
	SessionData.write_player_name(SessionData.player_name)
	MultiplayerManager.host_server_lobby()
func _on_server_join_button_down() -> void:
	var room_id = SessionData.load_latest_room_id()
	SessionData.player_name = player_name.text
	SessionData.write_player_name(SessionData.player_name)
	MultiplayerManager.join_server_lobby(room_id)
func _on_connect_network_button_down() -> void:
	var ip = ip_adress.text
	## 连接服务器前保存输入框中的用户名，公共大厅注册和后续房间身份使用同一名称。
	SessionData.player_name = player_name.text.strip_edges()
	if SessionData.player_name.is_empty():
		SessionData.player_name = "player"
	SessionData.write_player_name(SessionData.player_name)
	ServerManager.server_ip = ip
	MultiplayerManager.connect_server(ip,ServerManager.PORT)


func _on_server_find_button_down() -> void:
	MultiplayerManager.find_server_lobby()


func _on_replay_start_button_down() -> void:
	MultiplayerManager.disconnect_from_network()
	SessionData.is_game_started = true
	SessionData.current_mode = SessionData.GameMode.REPLAY
	Events.scene_change_request.emit(SceneManager.SceneType.REPLAY)
