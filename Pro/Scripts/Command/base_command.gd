##指令基类
##作用：传递用户指令，生成command后，调用Validate验证可行性
##完成验证后，调用excute修改GameState游戏状态
##注意：使用委托模式调用System做验证和执行	
class_name BaseCommand
extends Resource
#============枚举================
enum CommandType{
	ROTATE_SECTOR,#旋转地图
	CONFIRM_MAP,#确认地图
	CHOOSE_FACTION,#选择种族
	PLACE_BUILDING,#放置初始建筑
	CHOOSE_BOOSTER,#选择助推板
	BUILD,#建造建筑
	ADVANCE,#升级科技
	GAIN_TECH_TILE,#获得科技板
	COVER_TECH_TILE,#覆盖科技板
	ACTION,#选择行动
	ARTIFACT,#炸蛋
	EXCHANGE,#快速行动
	ENTER_SPACESHIP,#进入舰队
	FEDERATION,#宣布联邦
	SOCRE_FEDERATION,#重新获得联邦片奖励
	GAIN_FEDERATION,#获得联邦片
	PASS_ROUND,#结束大回合
	END_TURN,#AI用过小回合
	PASSIVE_POWER,#被动收入能量充能
	CHOOSE_POWER_INCOME,#选择魔力收入顺序
	SPECIAL_ACTION,#种族特殊能力指令
	BATCH,#特殊打包指令，表示带了一系列指令
}

#==============核心属性=============
@export var command_type:CommandType
@export var player_id:int	
@export var is_main_action:bool
@export var resolve_request_id:int
@export var allowed_phases:Array[GameState.GamePhaseType]
@export var is_animation:bool
#============虚函数===============
func _init(id:int = -1,request_id:int = -1) -> void:
	player_id = id
	resolve_request_id = request_id
	_set_up()
#============序列化函数===============
func to_dict()->Dictionary:
	return {
		"player_id":player_id,
		"command_type":command_type,
		"resolve_request_id":resolve_request_id,
	}
func from_dict(data:Dictionary):
	command_type = data["command_type"]
	player_id = data["player_id"]
	resolve_request_id = data["resolve_request_id"]
#==============核心函数=============
func _set_up():pass
func get_log_message(game:GameState)->String:return ""
func get_brief_message(game:GameState)->String:return ""
func to_visual_event()->Dictionary:return{}
func is_ignore_undo()->bool:return false
##验证函数
func validate(game:GameState)->bool:
	##如果是回应挂起任务,默认不是主行动，只要匹配挂起任务要求
	if resolve_request_id != -1:
		var request = game.peek_request(player_id)
		if request.is_empty():
			return false
		##验证是否匹配挂起任务
		if request["request_id"] != resolve_request_id:
			return false
		if _validate_request_match(request):
			return _validate_logic(game)

	##不是回应挂起行动，则判断是否有挂起行动，是否符合游戏阶段和主行动验证
	if not game.get_player_pending_requests(player_id).is_empty():
		return false
	##验证玩家回合验
	if game.get_current_player_id() != player_id:
		return false
	##验证是否符合游戏阶段
	if not allowed_phases.has(game.current_game_phase):
		return false
	##主行动验证
	if game._round_state.is_use_main_action and is_main_action:
		return false
	return _validate_logic(game)
##执行函数
func execute(game:GameState)->bool:
	if _execute_logic(game):
		if is_main_action and resolve_request_id == -1:
			game._round_state.is_use_main_action = true
		return true
	return false
##子类去写自己能匹配什么任务
func _validate_request_match(req:Dictionary)->bool:
	return false
##子类去写验证业务逻辑
func _validate_logic(game:GameState)->bool:
	return false
##子类去执行业务逻辑
func _execute_logic(game:GameState)->bool:
	return false

func is_animation_command()->bool:return is_animation
class SourceContext :
	var source_type:Enums.PendingSourceType
	var subtype:int
	var value:int
	var first:bool = true
	func to_dict()->Dictionary:
		return {
			"source_type":source_type,
			"subtype":subtype,
			"value":value,
			"first":first
		}
	
	func from_dict(data:Dictionary):
		source_type = data["source_type"]
		subtype = data["subtype"]
		value = data["value"]
		first = data.get("first",true)
