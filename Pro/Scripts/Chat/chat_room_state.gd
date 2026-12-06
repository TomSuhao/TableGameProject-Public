class_name ChatRoomState
extends RefCounted

## 专用服务器聊天频道的数据容器。
## ServerManager 用一个实例保存全局大厅频道，并为每个 RoomData 使用独立实例保存局内频道。

## 大厅聊天在任何时刻允许保留的最大消息数量。
const LOBBY_HISTORY_LIMIT: int = 100
## 单条聊天消息允许包含的最大 Unicode 字符数量。
const MESSAGE_LENGTH_LIMIT: int = 500
## 同一连接两次成功发送消息之间要求的最小毫秒间隔。
const SEND_COOLDOWN_MSEC: int = 1000

## 大厅频道，数值必须与 ChatManager.Channel.LOBBY 保持一致。
const LOBBY_CHANNEL: int = 0
## 局内频道，数值必须与 ChatManager.Channel.GAME 保持一致。
const GAME_CHANNEL: int = 1

## 当前状态实例最近的大厅消息；全局大厅实例写入后始终裁剪到 LOBBY_HISTORY_LIMIT 条。
var lobby_messages: Array[Dictionary] = []
## 当前房间全部局内消息，仅在房间销毁时释放。
var game_messages: Array[Dictionary] = []
## 下一条大厅消息使用的递增序号，用于客户端排序和去重。
var next_lobby_sequence_id: int = 1
## 下一条局内消息使用的递增序号，用于客户端排序和去重。
var next_game_sequence_id: int = 1
## 每个网络 peer 最近一次成功发送消息的单调时钟时间，供服务端限速。
var last_send_msec_by_peer: Dictionary[int, int] = {}


## 校验并追加一条由服务器确认身份的聊天消息。
## 返回字典固定包含 ok；成功时包含 message，失败时包含 error。
func append_message(peer_id: int, sender_name: String, channel: int, raw_content: String) -> Dictionary:
	var normalized_content := _normalize_content(raw_content)
	if normalized_content.is_empty():
		return {"ok": false, "error": "消息不能为空"}
	if normalized_content.length() > MESSAGE_LENGTH_LIMIT:
		return {"ok": false, "error": "消息不能超过500个字符"}
	if channel != LOBBY_CHANNEL and channel != GAME_CHANNEL:
		return {"ok": false, "error": "聊天频道无效"}

	var current_msec := Time.get_ticks_msec()
	if last_send_msec_by_peer.has(peer_id):
		var elapsed_msec: int = current_msec - last_send_msec_by_peer[peer_id]
		if elapsed_msec < SEND_COOLDOWN_MSEC:
			return {"ok": false, "error": "发送过于频繁，请稍后再试"}

	var canonical_name := sender_name.strip_edges()
	if canonical_name.is_empty():
		canonical_name = "player"

	var message := {
		"channel": channel,
		"sequence_id": _take_next_sequence_id(channel),
		"sender_name": canonical_name,
		"content": normalized_content,
		"sent_at_unix": int(Time.get_unix_time_from_system()),
	}
	last_send_msec_by_peer[peer_id] = current_msec
	if channel == LOBBY_CHANNEL:
		lobby_messages.append(message)
		trim_lobby_history()
	else:
		game_messages.append(message)
	return {"ok": true, "message": message}


## 返回指定频道的消息副本，防止调用者直接修改服务端权威历史。
func get_messages(channel: int) -> Array[Dictionary]:
	if channel == GAME_CHANNEL:
		return game_messages.duplicate(true)
	return lobby_messages.duplicate(true)


## 开始一局新游戏时清空房间实例的局内历史并重置其序号。
func begin_game_chat() -> void:
	game_messages.clear()
	next_game_sequence_id = 1


## 删除指定 peer 的限速状态，避免断开的连接持续占用字典内存。
func remove_peer(peer_id: int) -> void:
	last_send_msec_by_peer.erase(peer_id)


## 将大厅历史裁剪为最新 100 条；写入时和服务器定时巡检时都会调用。
func trim_lobby_history() -> void:
	var overflow_count := lobby_messages.size() - LOBBY_HISTORY_LIMIT
	if overflow_count > 0:
		lobby_messages = lobby_messages.slice(overflow_count)


## 获取并递增指定频道的消息序号。
func _take_next_sequence_id(channel: int) -> int:
	if channel == GAME_CHANNEL:
		var sequence_id := next_game_sequence_id
		next_game_sequence_id += 1
		return sequence_id
	var sequence_id := next_lobby_sequence_id
	next_lobby_sequence_id += 1
	return sequence_id


## 将网络输入规范化为单行纯文本，并移除不可显示的控制字符。
func _normalize_content(raw_content: String) -> String:
	var normalized_content := ""
	for index in raw_content.length():
		var codepoint := raw_content.unicode_at(index)
		if codepoint == 9 or codepoint == 10 or codepoint == 13:
			normalized_content += " "
		elif codepoint >= 32 and codepoint != 127:
			normalized_content += String.chr(codepoint)
	return normalized_content.strip_edges()
