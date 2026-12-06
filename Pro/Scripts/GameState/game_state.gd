##作用：存档游戏的所有信息,作为数据源注入其他Manager中，处理验证玩家意图Command，更新游戏信息
##处理回合逻辑
##调用逻辑：GameControll通过Command更改GameState信息
##执行逻辑：GameState发送更新信号给GameController协调
#=====================================================
class_name GameState
extends Resource
#=========================常量=======================
enum  GamePhaseType{
				LOBBY, #游戏开始,等待进入房间
				ROTATE_SECTOR, #最后一个玩家旋转地图
				CHOOSE_FACTION, #轮流选择种族
				PLACE_BUILDING,#轮流放置建筑
				CHOOSE_BOOSTER,#选择助推板
				GAME_ROUND,#游戏6个大回合
				GAME_END#游戏结束
				}
#==========================核心属性=======================
@export var _game_id:String
@export var _board_state : BoardState
@export var _research_state : ResearchState
@export var _round_state : RoundState
@export var _action_state : ActionState
@export var _players :Dictionary[int,PlayerState]
@export var current_game_phase:GamePhaseType
@export var _sequence_id:int = 0##计数Command指令顺序，检测顺序错位
@export var _request_count:int = 0##计数挂起任务次数，为挂起任务赋值id
@export var pending_requests:Dictionary[int,Array]##所有玩家的挂起任务 key = player_id value = Array[Dictionary]玩家任务数组
#=========================虚函数=======================
func _init():
	_board_state = BoardState.new()
	_research_state = ResearchState.new()
	_round_state = RoundState.new()
	_action_state = ActionState.new()
	current_game_phase = GamePhaseType.LOBBY
#==================序列化函数========================
func to_dict()->Dictionary:
	var players : Dictionary[int,Dictionary]
	for id in _players:
		players[id] = _players[id].to_dict()
	return {
		"game_id":_game_id,
		"current_game_phase":current_game_phase,
		"pending_requests":pending_requests,
		"request_count":_request_count,
		"sequence_id":_sequence_id,
		"board_state":_board_state.to_dict(),
		"research_state":_research_state.to_dict(),
		"action_state":_action_state.to_dict(),
		"round_state":_round_state.to_dict(),
		"players":players,
	}
func from_dict(data:Dictionary):
	_players.clear()
	_game_id = data.get("game_id","")
	current_game_phase = data["current_game_phase"]
	pending_requests = data["pending_requests"]
	_request_count = data["request_count"]
	_sequence_id = data["sequence_id"]
	_board_state.from_dict(data["board_state"])
	_research_state.from_dict(data["research_state"])
	_action_state.from_dict(data["action_state"])
	_round_state.from_dict(data["round_state"])
	for id in data["players"]:
		_players[id] = PlayerState.new()
		_players[id].from_dict(data["players"][id]) 
func serialize_full_state()->PackedByteArray:
	return var_to_bytes(to_dict())
func deserialize_full_state(state_byte:PackedByteArray):
	var state_dict = bytes_to_var(state_byte)
	if not state_dict == null:
		from_dict(state_dict)
#========================信号处理函数===================

#========================核心函数======================
func push_request(id:int,req:Dictionary):
	req["request_id"] = _request_count
	_request_count += 1
	if not pending_requests.has(id):
		pending_requests[id] = [req]
	else:
		pending_requests[id].push_back(req)
func push_front_request(id:int,req:Dictionary):
	req["request_id"] = _request_count
	_request_count += 1
	if not pending_requests.has(id):
		pending_requests[id] = [req]
	else:
		pending_requests[id].push_front(req)
func pop_request(id:int)->Dictionary:
	if not pending_requests.has(id):
		pending_requests[id] = []
	if pending_requests[id].is_empty():
		return {}
	return pending_requests[id].pop_back()
func peek_request(id:int)->Dictionary:
	if not pending_requests.has(id):
		pending_requests[id] = []
	if pending_requests[id].is_empty():
		return {}
	return pending_requests[id].back()
func set_current_game_phase(type:GamePhaseType):
	current_game_phase = type
#------------查询函数-------------
func get_player(id:int)->PlayerState:
	return _players.get(id)
func get_player_pending_requests(id:int)->Array:
	return pending_requests.get(id,[])
func is_pending_requests_empty()->bool:
	for id in pending_requests:
		if not pending_requests[id].is_empty():
			return false
	return true
func get_current_player_id()->int:
	if current_game_phase == GamePhaseType.GAME_ROUND:
		if not _round_state.phase_queue.is_empty():
			return _round_state.phase_queue.front()
		if _round_state.current_round_phase != RoundState.RoundPhaseType.ACTION:
			return -1
		if _round_state.player_order_index<0 or _round_state.player_order_index >= _round_state.turn_order.size():
			return -1
		else:
			return _round_state.turn_order[_round_state.player_order_index]
	else:
		if _round_state.phase_queue.is_empty():
			return -1
		else:
			return _round_state.phase_queue.front()
#=======================内部函数====================
