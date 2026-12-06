extends Node
#=======枚举=========
enum RoomState{
	LOBBY,
	GAME,
	END,
}
#=======常数============
const PORT = 8080
const ROOM_EMPTY_TIMEOUT = 30*60#半个小时空房间摧毁
const ROOM_HARD_TIMEOUT = 12*60*60#12个小时强制摧毁
const TIMEOUT_LIMIT = 3*24*3600 #3天未连接，删除token内存

#==========核心属性=============
var server_ip:String = BackendConfig.GAME_SERVER_URL
#var server_ip:String = "ws://192.168.0.105:8080"
var buffer_size:int = 1024*1024*10
var active_room:Dictionary[int,RoomData] #key: room_id #value:{gamecontroller:Gamecontroller,peer_to_id:dictionary,peer_to_name:dictionary
var peer_to_room:Dictionary[int,int]
## 全服务器公共大厅聊天状态，不属于任何 RoomData，服务器运行期间始终保留最新100条。
var lobby_chat_state: ChatRoomState = ChatRoomState.new()
## 已登录专用服务器的 peer 与用户名映射，包含尚未加入房间以及处于等待房间的玩家。
var lobby_peer_to_name: Dictionary[int, String] = {}
var token_last_ping:Dictionary[String,float]
var token_to_peer:Dictionary[String,int]
var peer = WebSocketMultiplayerPeer.new()
#============核心函数=============
func _ready() -> void:
	if OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless":
		peer.inbound_buffer_size = buffer_size
		peer.outbound_buffer_size = buffer_size
		var err = peer.create_server(PORT)
		if err != OK:
			print("服务器创建失败",err)
			return
		multiplayer.multiplayer_peer = peer
		MultiplayerManager.current_net_mode = MultiplayerManager.NetMode.SERVER
		print("服务器创建成功")
		multiplayer.peer_disconnected.connect(_on_peer_disconnect)
		var gc_timer = Timer.new()
		gc_timer.wait_time = 60
		gc_timer.autostart = true
		gc_timer.timeout.connect(_on_garbage_collection_tick)
		add_child(gc_timer)
		
		var timeout_timer = Timer.new()
		timeout_timer.wait_time = 3600
		timeout_timer.autostart = true
		## 连接 Callable 本身，避免启动时误调用函数并将 null 传给 Signal.connect。
		timeout_timer.timeout.connect(_check_token_timeouts)
		add_child(timeout_timer)
func _process(delta: float) -> void:
	if OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless":
		if peer:
			peer.poll()
#---------------客户端接口--------------
@rpc("any_peer","call_remote","reliable")
func request_create_room(client_name:String):
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	_remove_player_from_room(sender_id)
	_register_lobby_chat_name(sender_id, client_name)
	randomize()
	var new_room_id:int = randi()%9000+1000
	while active_room.has(new_room_id):
		new_room_id = randi()%9000+1000
	
	var room_data = RoomData.new()
	room_data.peer_to_player[sender_id] = 0
	room_data.peer_to_name[sender_id] = client_name
	room_data.host_peer = sender_id
	room_data.create_time = Time.get_unix_time_from_system()
	active_room[new_room_id]=room_data
	peer_to_room[sender_id] = new_room_id
	print(room_data.peer_to_name[room_data.host_peer]," 创建房间")
	#回传给客户端
	MultiplayerManager._on_server_lobby_created.rpc_id(sender_id)
	
@rpc("any_peer","call_remote","reliable")
func request_join_room(room_id:int,client_name:String):
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	_remove_player_from_room(sender_id)
	_register_lobby_chat_name(sender_id, client_name)
	if active_room.has(room_id):
		peer_to_room[sender_id] = room_id
		var room = active_room[room_id]
		var peer_to_name = room.peer_to_name
		var peer_to_player = room.peer_to_player
		if peer_to_player.size()>MultiplayerManager.MAX_PEERS:
			return
		peer_to_name[sender_id] = client_name
		room.empty_since = 0
		if peer_to_player.size()==0:
			room.host_peer = sender_id
		##还未开始游戏
		if not room.is_game_started:
			##把剩余的座位分配给他
			var available_player_id:int = MultiplayerManager.SPECTATOR_ID
			for i in MultiplayerManager.MAX_SEAT:
				if player_to_peer(peer_to_player,i) == -1:
					available_player_id = i
					break
			peer_to_player[sender_id] = available_player_id
			
			##告诉客户端座位
			MultiplayerManager._client_receive_seat.rpc_id(sender_id,available_player_id)
			for peer_id in peer_to_player:
				MultiplayerManager._sync_peer_player.rpc_id(peer_id,peer_to_player,peer_to_name)
				MultiplayerManager.lobby_update.rpc_id(peer_id)		
		##游戏开始了,玩家先进入游戏
		else:
			peer_to_player[sender_id] = MultiplayerManager.SPECTATOR_ID
			##告诉客户端座位
			MultiplayerManager._client_receive_seat.rpc_id(sender_id,MultiplayerManager.SPECTATOR_ID)
			for peer_id in peer_to_player:
				MultiplayerManager._sync_peer_player.rpc_id(peer_id,peer_to_player,peer_to_name)
			##发送游戏状态
			MultiplayerManager._on_server_start_game.rpc_id(sender_id,room_id)
		## 加入进行中的游戏时切换到该房间的局内频道；等待房间仍使用公共大厅频道。
		if room.is_game_started:
			sync_chat_history(sender_id)

## 客户端主动退出当前房间，但继续保持专用服务器连接和公共大厅聊天。
@rpc("any_peer","call_remote","reliable")
func request_leave_room() -> void:
	if not multiplayer.is_server():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	_remove_player_from_room(sender_id)
	sync_chat_history(sender_id)
			
@rpc("any_peer","call_remote","reliable")
func request_start_game():
	if not multiplayer.is_server():
		return
	 
	var sender_id = multiplayer.get_remote_sender_id()
	if not peer_to_room.has(sender_id):
		return
	var room_id = peer_to_room[sender_id]
	var room = active_room[room_id]
	var peer_to_player = room.peer_to_player
	if sender_id != room.host_peer:
		return
	if room.is_game_started:
		return
	#初始化游戏数据
	var new_game = GameController.new()
	new_game.room_id =room_id
	room.gamecontroller = new_game
	var gamestate = SetupSystem.apply_setup_game_online(peer_to_player)
	new_game.gamestate = gamestate
	new_game.initial_state_dict = gamestate.duplicate(true).to_dict()
	PhaseSystem.check_and_advance_phase(gamestate)
	add_child(new_game)
	if not room.is_game_started:
		room.is_game_started = true
		## 每局使用全新的局内聊天历史，大厅消息仍保留在房间内但不再下发。
		room.chat_state.begin_game_chat()
		for peer_id in peer_to_player:
			sync_chat_history(peer_id)
			MultiplayerManager._on_server_start_game.rpc_id(peer_id,room_id)
@rpc("any_peer","call_remote","reliable")
func request_choose_seat(seat:int):
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	if not peer_to_room.has(sender_id):
		return
	var room_id = peer_to_room[sender_id]
	var room = active_room[room_id]
	var peer_to_player = room.peer_to_player
	var peer_to_name = room.peer_to_name
	if player_to_peer(peer_to_player,seat) == -1:
		if peer_to_player.has(sender_id):
			peer_to_player.erase(sender_id)
		peer_to_player[sender_id] = seat
		##广播给对应peer
		for peer_id in peer_to_player:
			MultiplayerManager._sync_peer_player.rpc_id(peer_id,peer_to_player,peer_to_name)
		MultiplayerManager._client_receive_seat.rpc_id(sender_id,seat)
@rpc("any_peer","call_remote","reliable")
func request_load_game(save_bytes:PackedByteArray):
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	if not peer_to_room.has(sender_id):
		return
	var room_id = peer_to_room[sender_id]
	var room = active_room[room_id]
	var peer_to_player = room.peer_to_player
	var peer_to_name = room.peer_to_name
	var gamecontroller = room.gamecontroller
	if sender_id != room.host_peer:
		return
	for p in peer_to_player:
		peer_to_player[p] = MultiplayerManager.SPECTATOR_ID
	gamecontroller.server_load_game(save_bytes)
	MultiplayerManager.send_save_data_to_clients(save_bytes,peer_to_player.keys())
	for peer_id in peer_to_player:
		MultiplayerManager._sync_peer_player.rpc_id(peer_id,peer_to_player,peer_to_name)
	
@rpc("any_peer","call_remote","reliable")
func request_undo():
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	if not peer_to_room.has(sender_id):
		return
	var room_id = peer_to_room[sender_id]
	var room = active_room[room_id]
	var gamecontroller = room.gamecontroller
	if room.peer_to_player[sender_id] == -1:
		return
	if gamecontroller.last_state == null:
		return
	gamecontroller.gamestate = gamecontroller.last_state
	gamecontroller.last_state = null
	while gamecontroller.command_history.size()>0 and CommandFactory.create_from_dict(gamecontroller.command_history.back()).is_ignore_undo():
		gamecontroller.command_history.pop_back()
	gamecontroller.command_history.pop_back()
	gamecontroller.send_sync_to_clients()
	PhaseSystem.check_and_advance_phase(gamecontroller.gamestate)
@rpc("any_peer","call_remote","reliable")
func request_room_list():
	if not multiplayer.is_server():
		return
	var sender_id = multiplayer.get_remote_sender_id()
	var room_list_data:Array[Dictionary]
	for room_id in active_room:
		var room  = active_room[room_id]
		var gamecontroller = room.gamecontroller
		var member_count = room.peer_to_player.size()
		var room_state:RoomState
		if member_count == 0:
			continue
		if gamecontroller !=null:
			if AIAgent._is_game_over(gamecontroller.gamestate):
				room_state = RoomState.END
				##游戏结束，房间隐藏
				continue
			else:
				room_state = RoomState.GAME
		else:
			room_state = RoomState.LOBBY
			##在大厅所有玩家都离开了，房间隐藏
		var host_name = str(room_id)
		if member_count>0:
			host_name = room.peer_to_name[room.host_peer]
		var room_data = {
			"room_id":room_id,
			"host_name":host_name,
			"room_state":room_state,
		}
		room_list_data.append(room_data)
	MultiplayerManager._on_server_room_list_updated.rpc_id(sender_id,room_list_data)
#-----------客户端连接-------------
func _on_peer_disconnect(id:int):
	_remove_player_from_room(id)
	lobby_chat_state.remove_peer(id)
	lobby_peer_to_name.erase(id)

## 客户端连接专用服务器后登记公共大厅显示名，并立即同步全局大厅历史。
## 身份取自该连接提交的登录名，后续建房或入房时会用最新保存名覆盖。
@rpc("any_peer", "call_remote", "reliable")
func register_lobby_chat_user(client_name: String) -> void:
	if not multiplayer.is_server():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	_register_lobby_chat_name(sender_id, client_name)
	sync_chat_history(sender_id)
@rpc("any_peer","call_remote","reliable")
func server_receive_ping():
	pass
	#var sender_id = multiplayer.get_remote_sender_id()
	#peer_last_ping[sender_id] = Time.get_unix_time_from_system()
func _check_token_timeouts():
	var curren_time = Time.get_unix_time_from_system()
	for token in token_last_ping.keys():
		if curren_time - token_last_ping[token] > TIMEOUT_LIMIT:
			multiplayer.multiplayer_peer.disconnect_peer(token_to_peer[token])
			_remove_player_from_room(token_to_peer[token])
			token_last_ping.erase(token)
			token_to_peer.erase(token)
			
@rpc("any_peer","call_remote","reliable")
func server_process_token(token:String):
	if not multiplayer.is_server() or not DisplayServer.get_name() == "headless":
		return
	var new_peer_id = multiplayer.get_remote_sender_id()
	if token_to_peer.has(token):
		var old_peer_id = token_to_peer[token]
		if old_peer_id != new_peer_id:
			multiplayer.multiplayer_peer.disconnect_peer(old_peer_id)
			_remove_player_from_room(old_peer_id)
		token_to_peer[token] = new_peer_id
		token_last_ping[token] = Time.get_unix_time_from_system()
	else:
		token_to_peer[token] = new_peer_id
		token_last_ping[token] = Time.get_unix_time_from_system()
#---------内部函数--------------------
func _on_garbage_collection_tick():
	var current_time = Time.get_unix_time_from_system()
	## 公共大厅历史独立于房间执行兜底裁剪，房间创建和销毁不会影响它。
	lobby_chat_state.trim_lobby_history()
	for room_id in active_room.keys():
		var room = active_room[room_id]
		if current_time - room.create_time > ROOM_HARD_TIMEOUT:
			_destory_room(room_id)
			continue
		#if is_player_empty(room.peer_to_player):
			#room.empty_since = Time.get_unix_time_from_system()
		if room.empty_since > 0:
			if current_time - room.empty_since > ROOM_EMPTY_TIMEOUT:
				_destory_room(room_id)
func _destory_room(room_id:int):
	if not active_room.has(room_id):
		return
	var room = active_room[room_id]
	var gamecontroller = room.gamecontroller
	var peer_ids = room.peer_to_name.keys()
	for peer_id in peer_ids:
		_remove_player_from_room(peer_id)
	for peer_id in peer_ids:
		peer.disconnect_peer(peer_id)
	if is_instance_valid(gamecontroller):
		gamecontroller.queue_free()
	active_room.erase(room_id)
func _remove_player_from_room(id:int):
	if not multiplayer.is_server():
		return
	if not peer_to_room.has(id):
		return
	var room_id = peer_to_room[id]
	var room = active_room[room_id]
	var peer_to_player = room.peer_to_player
	var peer_to_name = room.peer_to_name
	## 只清除该房间局内聊天的限速记录；公共大厅身份和历史继续保留。
	room.chat_state.remove_peer(id)
	peer_to_room.erase(id)
	if peer_to_player.has(id):
		peer_to_player.erase(id)
		peer_to_name.erase(id)
		for peer_id in peer_to_player:
			MultiplayerManager._sync_peer_player.rpc_id(peer_id,peer_to_player,peer_to_name)
		if not room.is_game_started:
			for peer_id in peer_to_player:
				MultiplayerManager.lobby_update.rpc_id(peer_id)
		if peer_to_player.is_empty():
			room.empty_since = Time.get_unix_time_from_system()
			return
		else:
			if room.host_peer == id:
				var new_host_id = room.peer_to_player.keys()[0]
				room.host_peer = new_host_id
#-----------内部路由--------------------
func route_command(sender_id:int,cmd_dict:Dictionary):
	if peer_to_room.has(sender_id):
		var room_id = peer_to_room[sender_id]
		var game_controller = active_room[room_id].gamecontroller
		game_controller._on_command_received_as_host(cmd_dict,sender_id)
func route_full_sync(sender_id:int):
	if peer_to_room.has(sender_id):
		var room_id = peer_to_room[sender_id]
		var game_controller = active_room[room_id].gamecontroller
		game_controller._on_received_sync_request_as_host(sender_id)

## 处理一条客户端聊天请求。
## 未进入已开局房间时写入全服务器公共大厅；进入游戏后只写入所在房间的局内频道。
func handle_chat_message(sender_id: int, content: String) -> void:
	if not multiplayer.is_server() or not lobby_peer_to_name.has(sender_id):
		return
	var channel := _get_chat_channel(sender_id)
	var chat_state := lobby_chat_state
	var sender_name: String = lobby_peer_to_name[sender_id]
	if channel == ChatRoomState.GAME_CHANNEL:
		var room_id: int = peer_to_room[sender_id]
		var room: RoomData = active_room[room_id]
		chat_state = room.chat_state
		sender_name = room.peer_to_name.get(sender_id, sender_name)
	var result := chat_state.append_message(sender_id, sender_name, channel, content)
	if not result["ok"]:
		ChatManager._client_receive_send_rejection.rpc_id(sender_id, str(result["error"]))
		return
	var message: Dictionary = result["message"]
	for peer_id in _get_chat_recipients(sender_id, channel):
		ChatManager._client_receive_message.rpc_id(peer_id, message)


## 同步发送者当前界面对应的历史：大厅使用全局100条，游戏使用所在房间的局内历史。
## 分批大小固定为 ChatManager.HISTORY_CHUNK_SIZE，避免局内无上限历史形成超大 RPC。
func sync_chat_history(peer_id: int) -> void:
	if not multiplayer.is_server() or not lobby_peer_to_name.has(peer_id):
		return
	var channel := _get_chat_channel(peer_id)
	var messages: Array[Dictionary]
	if channel == ChatRoomState.GAME_CHANNEL:
		var room_id: int = peer_to_room[peer_id]
		messages = active_room[room_id].chat_state.get_messages(channel)
	else:
		messages = lobby_chat_state.get_messages(ChatRoomState.LOBBY_CHANNEL)
	ChatManager._client_begin_history_sync.rpc_id(peer_id, channel)
	for start_index in range(0, messages.size(), ChatManager.HISTORY_CHUNK_SIZE):
		var chunk: Array[Dictionary] = []
		var end_index: int = mini(start_index + ChatManager.HISTORY_CHUNK_SIZE, messages.size())
		for message_index in range(start_index, end_index):
			chunk.append(messages[message_index])
		ChatManager._client_receive_history_chunk.rpc_id(peer_id, channel, chunk)
	ChatManager._client_finish_history_sync.rpc_id(peer_id, channel)


## 保存公共大厅使用的服务器权威用户名；空名称统一回退为 player。
func _register_lobby_chat_name(peer_id: int, client_name: String) -> void:
	var normalized_name := client_name.strip_edges()
	if normalized_name.is_empty():
		normalized_name = "player"
	lobby_peer_to_name[peer_id] = normalized_name


## 根据玩家是否处于已经开始的有效房间判断当前聊天频道。
func _get_chat_channel(peer_id: int) -> int:
	if peer_to_room.has(peer_id):
		var room_id: int = peer_to_room[peer_id]
		if active_room.has(room_id) and active_room[room_id].is_game_started:
			return ChatRoomState.GAME_CHANNEL
	return ChatRoomState.LOBBY_CHANNEL


## 返回当前频道的广播目标；大厅覆盖所有未进入游戏的已登录连接，局内仅覆盖同房间成员。
func _get_chat_recipients(sender_id: int, channel: int) -> Array[int]:
	var recipients: Array[int] = []
	if channel == ChatRoomState.GAME_CHANNEL:
		if not peer_to_room.has(sender_id):
			return recipients
		var room_id: int = peer_to_room[sender_id]
		if active_room.has(room_id):
			for peer_id in active_room[room_id].peer_to_player:
				recipients.append(peer_id)
		return recipients
	for peer_id in lobby_peer_to_name:
		if _get_chat_channel(peer_id) == ChatRoomState.LOBBY_CHANNEL:
			recipients.append(peer_id)
	return recipients

##玩家id对应的peer，如果没有peer则返回-1
static func player_to_peer(peer_to_player:Dictionary[int,int],id:int)->int:
	if id == -1:
		return -1
	for p in peer_to_player:
		if peer_to_player[p] == id:
			return p
	return -1
static func is_player_empty(peer_to_player:Dictionary[int,int])->bool:
	for peer_id in peer_to_player:
		if peer_to_player[peer_id] >=0:
			return false
	return true
class RoomData:
	var gamecontroller:GameController
	var peer_to_player:Dictionary[int,int]
	var peer_to_name:Dictionary[int,String]
	## 当前房间专属的局内聊天历史、序号与限速状态；公共大厅历史不存放于此。
	var chat_state: ChatRoomState = ChatRoomState.new()
	var is_game_started:bool = false
	var host_peer:int
	var create_time:float
	var empty_since:float = 0
