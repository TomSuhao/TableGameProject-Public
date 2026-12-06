extends Node
#=========信号========
signal command_received_from_client(cmd_dict:Dictionary,sender_id:int)
signal command_broadcasted_from_host(cmd_dict:Dictionary)
signal full_sync_request_from_client(client_id:int)
signal full_sync_received_from_host(state_byte:Dictionary)
signal save_data_received_from_host(save_bytes:PackedByteArray)
signal lobby_players_update(player_infor:Array[Dictionary])
signal host_disconnect
signal player_network_change
signal player_choose_seat(seat:int)

signal lobby_create(lobby_id:int)
signal lobby_join(lobby_id:int)
signal lobby_list_update(lobbies:Array)

signal room_list_update(rooms:Array)
#=========枚举============
enum NetMode{
	NONE,
	ENET,
	STEAM,
	SERVER,
}
#=========常数=============
const MAX_PEERS=9999
const MAX_SEAT=4
const SPECTATOR_ID = -1
#=========核心属性============
var peer = ENetMultiplayerPeer.new()
var web_peer = WebSocketMultiplayerPeer.new()
var steam_peer
var peer_to_player:Dictionary[int,int]
var peer_to_name:Dictionary[int,String]
var current_net_mode = NetMode.NONE
var current_lobby_id:int = 0
var host_peer_id:int = 1
#--------计时器---------
var reconnect_timer:Timer
var timeout_timer:Timer
var heartbeat_timer:Timer
var steam_api = null
#===========核心函数========
func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connect)
	multiplayer.peer_disconnected.connect(_on_peer_disconnect)
	multiplayer.server_disconnected.connect(_on_server_disconnect)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.connected_to_server.connect(_on_server_connect)
	if ClassDB.class_exists("SteamMultiplayerPeer") and Engine.has_singleton("Steam"):
		steam_peer = ClassDB.instantiate("SteamMultiplayerPeer")
		steam_api = Engine.get_singleton("Steam")
		steam_api.lobby_created.connect(_on_steam_lobby_created)
		steam_api.lobby_joined.connect(_on_steam_lobby_joined)
		steam_api.lobby_match_list.connect(_on_steam_lobby_match_list)
	
	reconnect_timer = Timer.new()
	reconnect_timer.wait_time = 1
	reconnect_timer.timeout.connect(_attempt_reconnect)
	reconnect_timer.autostart = true
	add_child(reconnect_timer)
	
	timeout_timer = Timer.new()
	timeout_timer.one_shot = true
	timeout_timer.timeout.connect(_on_custom_timeout)
	add_child(timeout_timer)
	
	heartbeat_timer = Timer.new()
	heartbeat_timer.wait_time = 45
	heartbeat_timer.autostart = true
	heartbeat_timer.timeout.connect(_send_ping)
	add_child(heartbeat_timer)
func _process(delta: float) -> void:
	if OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless":
		return
	if web_peer:
		web_peer.poll()
#---------SERVER模式-----------
func connect_server(ip:String,port:int)->bool:
	disconnect_from_network()
	current_net_mode = NetMode.SERVER
	print("主动连接服务器")
	var err = web_peer.create_client("ws://"+ip+":"+str(port))
	if err != OK:
		return false
	multiplayer.multiplayer_peer = web_peer
	timeout_timer.start(5)
	return true
func _attempt_reconnect():
	if OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless":
		return
	if current_net_mode != NetMode.NONE and current_net_mode != NetMode.SERVER:
		return
	if SessionData.current_mode != SessionData.GameMode.ONLINE:
		return
	if not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	current_net_mode = NetMode.SERVER
	web_peer.inbound_buffer_size = ServerManager.buffer_size
	web_peer.outbound_buffer_size = ServerManager.buffer_size
	var err = web_peer.create_client(ServerManager.server_ip)
	if err == OK:
		print("尝试连接服务器")
		multiplayer.multiplayer_peer = web_peer
		timeout_timer.start(5)
func host_server_lobby():
	ServerManager.request_create_room.rpc_id(1,SessionData.player_name)
@rpc("authority","call_remote","reliable")
func _on_server_lobby_created():
	_register_host(multiplayer.get_unique_id(),SessionData.player_name)
	#更新ui
	lobby_update()
func find_server_lobby():
	ServerManager.request_room_list.rpc_id(1)
@rpc("authority","call_remote","reliable")
func _on_server_room_list_updated(room_list:Array[Dictionary]):
	room_list_update.emit(room_list)
func join_server_lobby(room_id:int):
	ServerManager.request_join_room.rpc_id(1,room_id,SessionData.player_name)

## 退出当前专用服务器房间但保持 WebSocket 连接，并回到公共大厅聊天频道。
## 本地身份和房间成员镜像在请求发出后立即清空，服务器随后下发权威大厅历史。
func leave_server_room() -> void:
	if current_net_mode != NetMode.SERVER:
		disconnect_from_network()
		return
	ServerManager.request_leave_room.rpc_id(1)
	peer_to_player.clear()
	peer_to_name.clear()
	SessionData.game_reset()
	lobby_players_update.emit([])

@rpc("authority","call_remote","reliable")
func lobby_update():
	#更新ui
	var current_players:Array[Dictionary]
	for peer_id in peer_to_player:
		var seat_id = peer_to_player[peer_id]
		var player_name = peer_to_name[peer_id]
		current_players.append({"seat_id":seat_id,"player_name":player_name})
	lobby_players_update.emit(current_players)
func start_game():
	ServerManager.request_start_game.rpc_id(1)
@rpc("authority","call_remote","reliable")
func _on_server_start_game(room_id:int):
	SessionData.is_game_started = true
	SessionData.current_mode = SessionData.GameMode.ONLINE
	SessionData.write_latest_room_id(room_id)
	Events.scene_change_request.emit(SceneManager.SceneType.GAME)
	request_full_sync.call_deferred()
func _send_ping():
	if OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless":
		return
	if SessionData.current_mode != SessionData.GameMode.ONLINE:
		return
	if multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	if current_net_mode != NetMode.SERVER:
		return
	ServerManager.server_receive_ping.rpc_id(1)
#---------ENET模式--------------
func host_game(port:int)->bool:
	disconnect_from_network()
	current_net_mode = NetMode.ENET
	host_peer_id = 1
	var err = peer.create_server(port,MAX_PEERS)
	if err != OK:
		return false
	multiplayer.multiplayer_peer = peer
	_register_host(multiplayer.get_unique_id(),SessionData.player_name)
	_broadcast_lobby_state()
	return true
func join_game(ip:String,port:int)->bool:
	disconnect_from_network()
	current_net_mode = NetMode.ENET
	host_peer_id = 1
	var err = peer.create_client(ip,port)
	if err != OK:
		return false
	multiplayer.multiplayer_peer = peer
	return true

#---------STEAM模式---------------
func host_steam_lobby():
	disconnect_from_network()
	current_net_mode = NetMode.STEAM
	steam_api.createLobby(steam_api.LOBBY_TYPE_PUBLIC,MAX_PEERS)
func _on_steam_lobby_created(connect_flag:int,lobby_id:int):
	if current_net_mode != NetMode.STEAM:
		return
	if connect_flag == 1:
		print("大厅创建成功 ",lobby_id)
		current_lobby_id = lobby_id
		steam_api.setLobbyData(lobby_id,"name",steam_api.getPersonaName() +" 的房间")
		steam_api.setLobbyData(lobby_id,"game","gaiaproject_test_v0")
		steam_api.setLobbyData(lobby_id,"status","waiting")
		steam_api.setLobbyJoinable(lobby_id,true)
		host_peer_id = SteamManager.steam_id
		var err = steam_peer.create_host(0)
		if err == OK:
			multiplayer.multiplayer_peer = steam_peer
			_register_host(multiplayer.get_unique_id(),steam_api.getPersonaName())
			lobby_create.emit(lobby_id)
			_broadcast_lobby_state()
		else:
			print("创建主机peer失败 ",err)
			disconnect_from_network()
	else:
		print("创建房间失败",connect_flag)
func find_steam_lobby():
	current_net_mode = NetMode.STEAM
	print("开始搜索房间")
	steam_api.addRequestLobbyListStringFilter("game","gaiaproject_test_v0",steam_api.LOBBY_COMPARISON_EQUAL)
	steam_api.addRequestLobbyListDistanceFilter(steam_api.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	steam_api.requestLobbyList()
func _on_steam_lobby_match_list(lobbies:Array):
	var lobbies_detail:Array[Dictionary]
	for lobby_id in lobbies:
		var lobby_name = steam_api.getLobbyData(lobby_id,"name")
		var member_count = steam_api.getNumLobbyMembers(lobby_id)
		print("找到房间 ",lobby_name," ID: ",lobby_id," 人数：",member_count)
		lobbies_detail.append({
			"id":lobby_id,
			"name":lobby_name,
			"players":member_count
		})
	lobby_list_update.emit(lobbies_detail)
func join_steam_lobby(lobby_id:int):
	disconnect_from_network()
	print("尝试加入大厅 ",lobby_id)
	current_net_mode = NetMode.STEAM
	steam_api.joinLobby(lobby_id)
func _on_steam_lobby_joined(lobby_id:int,permissions:int,locked:bool,response:int):
	if current_net_mode != NetMode.STEAM:
		return
	if response == steam_api.CHAT_ROOM_ENTER_RESPONSE_SUCCESS:
		current_lobby_id = lobby_id
		host_peer_id = steam_api.getLobbyOwner(lobby_id)
		if host_peer_id == SteamManager.steam_id:
			return
		var member_count = steam_api.getNumLobbyMembers(lobby_id)
		print("加入大厅 ",lobby_id," 人数： ",member_count)
		var err = steam_peer.create_client(host_peer_id,0)
		if err == OK:
			multiplayer.multiplayer_peer = steam_peer
			lobby_join.emit(lobby_id)
		else:
				print("创建客户端peer失败 ",err)
				disconnect_from_network()
	else:
		print("加入房间失败",response)
#-----------通用逻辑------------------
func disconnect_from_network():
	## 聊天镜像不属于游戏状态；任何网络切换前都立即清除，防止跨房间残留。
	ChatManager.clear_local_state()
	if current_lobby_id >0:
		if steam_api != null:
			steam_api.leaveLobby(current_lobby_id)
		current_lobby_id = 0
		
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	
	current_net_mode = NetMode.NONE
	
	SessionData.game_reset()
	peer_to_player.clear()
	peer_to_name.clear()
	
func _register_host(host_peer_id:int,host_name:String):
	peer_to_player[host_peer_id] = 0
	peer_to_name[host_peer_id] = host_name
	SessionData.player_id = 0
##玩家id对应的peer，如果没有peer则返回-1
func player_to_peer(id:int)->int:
	for p in peer_to_player:
		if peer_to_player[p] == id:
			return p
	return -1
#-----------上行发送----------------
##GameController调用此函数发送执行到主机
func send_command_to_host(cmd_dict:Dictionary):
	if multiplayer.is_server():
		command_received_from_client.emit(cmd_dict,1)
	else:
		_on_received_command_from_client.rpc_id(1,cmd_dict)
##客户端请求全量状态数据
func request_full_sync():
	if not multiplayer.is_server():
		_on_client_request_sync.rpc_id(1)
##客户端请求座位
func request_seat(seat:int):
	if multiplayer.is_server():
		if player_to_peer(seat) == -1:
			if peer_to_player.has(1):
				peer_to_player.erase(1)
			peer_to_player[1] = seat
			_client_receive_seat(seat)
			_sync_peer_player.rpc(peer_to_player,peer_to_name)
	else:
		_on_receive_seat_request_from_client.rpc_id(1,seat)
	
##只有主机才会执行,将cmd交给GameController去做validate和execute
@rpc("any_peer","call_remote","reliable")
func _on_received_command_from_client(cmd_dict:Dictionary):
	var sender_id = multiplayer.get_remote_sender_id()
	if multiplayer.is_server():
		if OS.has_feature("dedicated_server")or DisplayServer.get_name() == "headless":
			ServerManager.route_command(sender_id,cmd_dict)
		else:
			command_received_from_client.emit(cmd_dict,sender_id)
@rpc("any_peer","call_remote","reliable")
func _on_receive_seat_request_from_client(seat:int):
	var sender_id = multiplayer.get_remote_sender_id()
	if multiplayer.is_server():
		if player_to_peer(seat) == -1:
			if peer_to_player.has(sender_id):
				peer_to_player.erase(sender_id)
			peer_to_player[sender_id] = seat
			_client_receive_seat.rpc_id(sender_id,seat)
			_sync_peer_player.rpc(peer_to_player,peer_to_name)
			
##发送全量状态请求，主机发信号给GameController拿到全量状态
@rpc("any_peer","call_remote","reliable")
func _on_client_request_sync():
	var sender_id = multiplayer.get_remote_sender_id()
	if multiplayer.is_server():
		if OS.has_feature("dedicated_server")or DisplayServer.get_name() == "headless":
			ServerManager.route_full_sync(sender_id)
		else:
			full_sync_request_from_client.emit(sender_id)
#-----------下行广播--------------
##主机在本地GameController验证并执行成功后，调用此函数同步给客户端
func broadcast_command_to_clients(cmd_dict:Dictionary,target_peers:Array[int] = []):
	if multiplayer.is_server():
		if target_peers.is_empty():
			_on_receive_broadcasted_command_from_host.rpc(cmd_dict)
		else:
			for peer_id in target_peers:
				_on_receive_broadcasted_command_from_host.rpc_id(peer_id,cmd_dict)
				
##发送全量状态给单独客户端
func send_full_sync_to_client(sync_dict:Dictionary,target_peer_id:int):
	if multiplayer.is_server():
		_on_receive_full_sync.rpc_id(target_peer_id,sync_dict)
##发送全量状态给所有客户端
func send_full_sync_to_clients(sync_dict:Dictionary,target_peers:Array[int] = []):
	if multiplayer.is_server():
		if target_peers.is_empty():
			_on_receive_full_sync.rpc(sync_dict)
		else:
			for peer_id in target_peers:
				_on_receive_full_sync.rpc_id(peer_id,sync_dict)
func send_save_data_to_clients(save_bytes:PackedByteArray,target_peers:Array[int] = []):
	if multiplayer.is_server():
		if target_peers.is_empty():
			for p in peer_to_player:
				peer_to_player[p] = SPECTATOR_ID
			_sync_peer_player.rpc(peer_to_player,peer_to_name)
			_on_receive_save_data.rpc(save_bytes)
		else:##需再考虑
			for peer_id in target_peers:
				_on_receive_save_data.rpc_id(peer_id,save_bytes)
##客户端收到主机的指令，发送信号给GameController调用
@rpc("authority","call_remote","reliable")
func _on_receive_broadcasted_command_from_host(cmd_dict:Dictionary):
	command_broadcasted_from_host.emit(cmd_dict)
##拿到全量状态，发送给客户端GameController
@rpc("authority","call_remote","reliable")
func _on_receive_full_sync(sync_dict:Dictionary):
	full_sync_received_from_host.emit(sync_dict)
@rpc("authority","call_remote","reliable")
func _on_receive_save_data(save_bytes:PackedByteArray):
	save_data_received_from_host.emit(save_bytes)
#------------客户端连接------------------
func _on_peer_connect(id:int):
	#客户端接收到连接信号，发送用户信息给主机
	print("peer连接 ",id)
	if not multiplayer.is_server():
		if id ==1:
			_server_process_login.rpc_id(1,SessionData.player_name)
			ServerManager.server_process_token.rpc_id(1,SessionData.session_token)
	#if OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless":
		#if id != 1:
			#ServerManager.peer_last_ping[id] = Time.get_unix_time_from_system()
func _on_peer_disconnect(drop_id:int):
	if multiplayer.is_server():
		if peer_to_player.has(drop_id):
			#游戏已经开始
			peer_to_player.erase(drop_id)
			peer_to_name.erase(drop_id)
			_sync_peer_player.rpc(peer_to_player,peer_to_name)
			if SessionData.is_game_started:
				##UI更新掉线玩家
				pass
			#游戏还未开始
			else:
				_broadcast_lobby_state()
func _on_server_connect():
	print("连接服务器")
	timeout_timer.stop()
	## 连接成功后登记公共大厅用户名；无需创建或加入房间即可收到大厅历史。
	if current_net_mode == NetMode.SERVER:
		ServerManager.register_lobby_chat_user.rpc_id(1, SessionData.player_name)
func _on_server_disconnect():
	print("服务器连接断开")
	disconnect_from_network()
	host_disconnect.emit()
func _on_connection_failed():
	print("连接失败")
	timeout_timer.stop()
	disconnect_from_network()
func _on_custom_timeout():
	if multiplayer.multiplayer_peer != null and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTING:
		print("尝试连接服务器超时")
		disconnect_from_network()
##客户端逻辑，接受座位信息
@rpc("authority","call_remote","reliable")
func _client_receive_seat(seat_id:int):
	SessionData.player_id = seat_id
	if SessionData.is_game_started:
		player_choose_seat.emit(seat_id)
##客户端逻辑，进入了进行中的游戏
@rpc("authority","call_remote","reliable")
func _client_enter_ongoing_game():
	SessionData.is_game_started = true
	SessionData.current_mode = SessionData.GameMode.ONLINE
	Events.scene_change_request.emit(SceneManager.SceneType.GAME)
	request_full_sync.call_deferred()

##主机端逻辑，处理用户信息
@rpc("any_peer","call_remote","reliable")
func _server_process_login(client_name:String):
	if not multiplayer.is_server() or DisplayServer.get_name() == "headless":
		return 
	var sender_id = multiplayer.get_remote_sender_id()
	if peer_to_player.size()==MAX_PEERS:
			peer.disconnect_peer(sender_id)
			return
	peer_to_name[sender_id] = client_name
	##还未开始游戏
	if not SessionData.is_game_started:
		##把剩余的座位分配给他
		var available_player_id:int = SPECTATOR_ID
		for i in MAX_SEAT:
			if player_to_peer(i) == -1:
				available_player_id = i
				break
		peer_to_player[sender_id] = available_player_id
		
		##告诉客户端座位
		_client_receive_seat.rpc_id(sender_id,available_player_id)
		_sync_peer_player.rpc(peer_to_player,peer_to_name)
		##UI更新
		_broadcast_lobby_state()
	##游戏开始了,玩家先进入游戏
	else:
		peer_to_player[sender_id] = SPECTATOR_ID
		
		##告诉客户端座位
		_client_receive_seat.rpc_id(sender_id,SPECTATOR_ID)
		_sync_peer_player.rpc(peer_to_player,peer_to_name)
		##发送游戏状态
		_client_enter_ongoing_game.rpc_id(sender_id)
		
func _broadcast_lobby_state():
	if multiplayer.is_server():
		var current_players:Array[Dictionary]
		for peer_id in peer_to_player:
			var seat_id = peer_to_player[peer_id]
			var player_name = peer_to_name[peer_id]
			current_players.append({"seat_id":seat_id,"player_name":player_name})
		_recevie_lobby_update.rpc(current_players)

@rpc("authority","call_local","reliable")
func _recevie_lobby_update(players_info:Array[Dictionary]):
	lobby_players_update.emit(players_info)
@rpc("authority","call_local","reliable")
func _sync_peer_player(p_to_p:Dictionary[int,int],p_to_n:Dictionary[int,String]):
	peer_to_player = p_to_p
	peer_to_name = p_to_n
	player_network_change.emit()
