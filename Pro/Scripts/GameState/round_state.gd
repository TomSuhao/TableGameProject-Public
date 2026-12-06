##随机设置助推板，回合计分，终局计分,以及轮次控制
class_name RoundState
extends Resource
#=============枚举==============
enum RoundPhaseType{
				BEGIN,#回合开始阶段
				INCOME,#收入阶段
				GAIA,#盖亚阶段
				ACTION,#行动阶段
				CLEAN_UP#回合整理阶段
				}
#==========常数==============
const ROUND_NUMBER = 6
const FINAL_SCORING_NUMBER = 2 
#==========核心属性============
@export var current_round_phase:RoundPhaseType
@export var turn_order:Array[int]##当前回合顺序
@export var pass_order:Array[int]##当前回合掉过顺序
@export var phase_queue:Array[int]##当前特殊阶段的待执行顺序
@export var player_order_index:int
@export var current_round:int##当前大回合,0表示未开始，1-6表示开始回合
@export var is_use_main_action:bool = false
@export var is_phase_triggered:bool = false ##阶段的逻辑触发，包括回合玩家确认，收入计算
@export var boosters:Dictionary[Enums.BoosterType,bool]##booster是否可用,true表示可用
#--------回合计分和助推板随机数--------
@export var _booster_random:Array[Enums.BoosterType]
@export var _round_scoring_random:Array[Enums.RoundScoringType]
@export var _final_scoring_random:Array[Enums.FinalScoringType]
#==============虚函数===============
func _init() -> void:
	_init_randoms()
#==============序列化函数===================
func to_dict()->Dictionary:
	return {
		"turn_order":turn_order,
		"pass_order":pass_order,
		"player_order_index":player_order_index,
		"phase_queue":phase_queue,
		"current_round":current_round,
		"current_round_phase":current_round_phase,
		"is_use_main_action":is_use_main_action,
		"is_phase_triggered":is_phase_triggered,
		"boosters":boosters,
		"randoms":{
			"booster_random":_booster_random,
			"round_scoring_random":_round_scoring_random,
			"final_scoring_random":_final_scoring_random
		}
		
	}
func from_dict(data:Dictionary):
	load_randoms(data["randoms"])
	turn_order = data["turn_order"]
	pass_order = data["pass_order"]
	phase_queue = data["phase_queue"]
	player_order_index = data["player_order_index"]
	current_round = data["current_round"]
	current_round_phase = data["current_round_phase"]
	is_use_main_action = data["is_use_main_action"]
	is_phase_triggered = data["is_phase_triggered"]
	boosters = data["boosters"]
#==============核心函数==================
func set_scoring():
	_round_scoring_random = _round_scoring_random.slice(0,ROUND_NUMBER)
	_final_scoring_random = _final_scoring_random.slice(0,FINAL_SCORING_NUMBER)
func set_booster(player_num:int):
	_booster_random = _booster_random.slice(0,3+player_num)
	for type in _booster_random:
		boosters[type] = true
func set_current_round_phase(type:RoundPhaseType):
	current_round_phase = type
func set_current_round(num:int):
	current_round = num
func set_turn_order(array:Array[int]):
	turn_order = array.duplicate(true)
func set_pass_order(array:Array[int]):
	pass_order = array.duplicate(true)
func set_player_order_index(num:int):
	player_order_index = num
func load_randoms(data:Dictionary):
	_booster_random = data["booster_random"]
	_round_scoring_random = data["round_scoring_random"]
	_final_scoring_random = data["final_scoring_random"]
#-------------查询相关----------------
func get_current_round_scoring()->RoundScoringConfig:
	return ConfigLoader.get_round_scoring_config(_round_scoring_random[current_round-1])
#=============内部函数====================
##随机设置科技板
func _random_set():
	_booster_random.shuffle()
	_round_scoring_random.shuffle()
	_final_scoring_random.shuffle()
func _init_randoms():
	_booster_random = ConfigLoader.get_boosters()
	_round_scoring_random = ConfigLoader.get_round_scorings()
	_final_scoring_random = ConfigLoader.get_final_scorings()
