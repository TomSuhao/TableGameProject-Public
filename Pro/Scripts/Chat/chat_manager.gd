extends Node

## 客户端聊天入口和网络 RPC 节点。
## 权威历史始终保存在专用服务器的 ServerManager.RoomData 中；此处仅保留界面显示镜像。

## 当前可用聊天频道或历史发生变化时通知 UI。
signal availability_changed(is_available: bool, channel: int)
## 开始接收一个频道的完整历史前通知 UI 清空旧内容。
signal history_sync_started(channel: int)
## 收到一批历史消息时通知 UI 增量追加，避免大历史一次渲染。
signal history_chunk_received(channel: int, messages: Array[Dictionary])
## 当前频道的全部历史同步完成时通知 UI 滚动到最新消息。
signal history_sync_finished(channel: int)
## 收到一条服务端确认的实时消息时通知 UI。
signal message_received(message: Dictionary)
## 服务端或本地校验拒绝发送时通知 UI 显示原因。
signal send_rejected(reason: String)
## 离开房间或网络断开时通知 UI 清除全部临时状态。
signal chat_reset

## 聊天频道类型；数值同时用于 RPC 数据和 ChatRoomState。
enum Channel {
	LOBBY,
	GAME,
}

## 聊天 RPC 使用的独立可靠传输通道，避免阻塞游戏命令默认通道。
const CHAT_TRANSFER_CHANNEL: int = 2
## 局内无上限历史同步时每个 RPC 数据包最多包含的消息数量。
const HISTORY_CHUNK_SIZE: int = 100

## 客户端当前是否已经由专用服务器注册为可聊天用户；大厅聊天不要求加入房间。
var _is_available: bool = false
## 客户端当前显示的频道，由服务端房间状态决定。
var _active_channel: int = Channel.LOBBY
## 两个频道的临时消息镜像，仅用于当前客户端 UI。
var _messages_by_channel: Dictionary = {
	Channel.LOBBY: [],
	Channel.GAME: [],
}
## 两个频道已经接收的序号集合，用于重连和分批同步时去重。
var _seen_sequences_by_channel: Dictionary = {
	Channel.LOBBY: {},
	Channel.GAME: {},
}


## 返回客户端是否已连接并注册到可使用聊天的专用服务器。
func is_available() -> bool:
	return _is_available and MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER


## 返回当前由服务端确认的聊天频道。
func get_active_channel() -> int:
	return _active_channel


## 返回指定频道的深拷贝，避免 UI 修改本地消息镜像。
func get_messages(channel: int) -> Array:
	if not _messages_by_channel.has(channel):
		return []
	return _messages_by_channel[channel].duplicate(true)


## 向专用服务器提交纯文本；客户端不提交用户名、时间或频道。
func send_message(content: String) -> void:
	if not is_available():
		send_rejected.emit("当前未连接聊天服务器")
		return
	_server_receive_message_request.rpc_id(1, content)


## 主动请求服务器根据当前场景重新同步公共大厅或所在房间的局内历史。
func request_history() -> void:
	if not is_available():
		return
	_server_receive_history_request.rpc_id(1)


## 清除客户端全部临时历史；仅在整个网络断开或切换网络模式时调用。
func clear_local_state() -> void:
	_is_available = false
	_active_channel = Channel.LOBBY
	_messages_by_channel[Channel.LOBBY] = []
	_messages_by_channel[Channel.GAME] = []
	_seen_sequences_by_channel[Channel.LOBBY] = {}
	_seen_sequences_by_channel[Channel.GAME] = {}
	chat_reset.emit()
	availability_changed.emit(false, _active_channel)


## 客户端到专用服务器的消息提交 RPC；服务端从远程发送者取得可信 peer_id。
@rpc("any_peer", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _server_receive_message_request(content: String) -> void:
	if not multiplayer.is_server() or not _is_dedicated_server():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	ServerManager.handle_chat_message(sender_id, content)


## 客户端到专用服务器的历史请求 RPC；服务器只按发送者所在房间返回数据。
@rpc("any_peer", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _server_receive_history_request() -> void:
	if not multiplayer.is_server() or not _is_dedicated_server():
		return
	ServerManager.sync_chat_history(multiplayer.get_remote_sender_id())


## 服务端开始下发历史的 RPC，同时切换客户端频道并清空该频道旧镜像。
@rpc("authority", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _client_begin_history_sync(channel: int) -> void:
	if not _is_valid_channel(channel):
		return
	## 返回公共大厅时释放上一房间的局内显示镜像；大厅镜像由随后下发的权威历史覆盖。
	if channel == Channel.LOBBY and _active_channel == Channel.GAME:
		_messages_by_channel[Channel.GAME] = []
		_seen_sequences_by_channel[Channel.GAME] = {}
	_active_channel = channel
	_is_available = true
	_messages_by_channel[channel] = []
	_seen_sequences_by_channel[channel] = {}
	availability_changed.emit(true, channel)
	history_sync_started.emit(channel)


## 服务端分批下发历史的 RPC；每条消息按频道和序号去重后写入显示镜像。
@rpc("authority", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _client_receive_history_chunk(channel: int, messages: Array[Dictionary]) -> void:
	if not _is_valid_channel(channel) or channel != _active_channel:
		return
	var accepted_messages: Array[Dictionary] = []
	for message in messages:
		if _append_message_to_cache(message):
			accepted_messages.append(message)
	if not accepted_messages.is_empty():
		history_chunk_received.emit(channel, accepted_messages)


## 服务端完成历史下发的 RPC；UI 可在此时执行最终滚动。
@rpc("authority", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _client_finish_history_sync(channel: int) -> void:
	if channel == _active_channel:
		history_sync_finished.emit(channel)


## 服务端广播实时消息的 RPC；只接受当前频道且未出现过的合法序号。
@rpc("authority", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _client_receive_message(message: Dictionary) -> void:
	if _append_message_to_cache(message):
		message_received.emit(message)


## 服务端返回发送失败原因的 RPC；错误不会进入聊天历史。
@rpc("authority", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _client_receive_send_rejection(reason: String) -> void:
	send_rejected.emit(reason)


## 服务端要求客户端离开旧房间时清空聊天状态的 RPC。
@rpc("authority", "call_remote", "reliable", CHAT_TRANSFER_CHANNEL)
func _client_reset_chat() -> void:
	clear_local_state()


## 将一条经过服务端确认的消息写入客户端镜像，并返回是否为新消息。
func _append_message_to_cache(message: Dictionary) -> bool:
	if not message.has("channel") or not message.has("sequence_id"):
		return false
	var channel: int = message["channel"]
	if not _is_valid_channel(channel) or channel != _active_channel:
		return false
	var sequence_id: int = message["sequence_id"]
	var seen_sequences: Dictionary = _seen_sequences_by_channel[channel]
	if seen_sequences.has(sequence_id):
		return false
	seen_sequences[sequence_id] = true
	_messages_by_channel[channel].append(message.duplicate(true))
	return true


## 判断 RPC 中的频道数值是否属于已定义频道。
func _is_valid_channel(channel: int) -> bool:
	return channel == Channel.LOBBY or channel == Channel.GAME


## 判断当前进程是否为承载多房间的专用服务器。
func _is_dedicated_server() -> bool:
	return OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless"
