##初始化公共行动区域和舰队行动区域
class_name ActionState
extends Resource
#=========常数=============
const ARTIFACT_SLOT = 4
#========核心属性==========
@export var spaceship_board_id:int
@export var action_board_id:int
@export var actions:Dictionary[Enums.ActionType,bool]##所有公共行动，包含舰队行动 true表示可用
@export var spaceship_player:Dictionary[Enums.SpaceshipType,Array]={
	Enums.SpaceshipType.GAIA_FEDERATION:[],
	Enums.SpaceshipType.ERIDANI_EMPIRE:[],
	Enums.SpaceshipType.VOKRON_DIRECTORATE:[],
	Enums.SpaceshipType.NAUTILAKS:[],
}
@export var artifacts:Dictionary[Enums.ArtifactType,bool]
#------------随机数----------------
@export var _artifact_random: Array[Enums.ArtifactType]
#-----------辅助函数---------------
@export var _action_to_spaceship_type:Dictionary[Enums.ActionType,Enums.SpaceshipType]
#=============虚函数===================
func _init() -> void:
	_init_randoms()
#=============序列化函数================
func to_dict()->Dictionary:
	return {
		"spaceship_board_id":spaceship_board_id,
		"action_board_id":action_board_id,
		"actions":actions,
		"spaceship_player":spaceship_player,
		"artifacts":artifacts,
		"randoms":{
			"artifact_random":_artifact_random
		}
		
	}
func from_dict(data:Dictionary):
	load_randoms(data["randoms"])
	action_board_id = data["action_board_id"]
	spaceship_board_id = data["spaceship_board_id"]
	actions = data["actions"]
	spaceship_player = data["spaceship_player"]
	artifacts = data["artifacts"]
	set_auxiliary()
#=============核心函数==================
func set_action_board():
	set_actions()
	set_artifacts()
func set_auxiliary():
	_action_to_spaceship_type.clear()
	var spaceship_board = ConfigLoader.get_spaceship_board_config(spaceship_board_id)
	for action in spaceship_board.gaia_federation_action:
		_action_to_spaceship_type[action.action_type] = Enums.SpaceshipType.GAIA_FEDERATION
	for action in spaceship_board.eridani_empire_action:
		_action_to_spaceship_type[action.action_type] = Enums.SpaceshipType.ERIDANI_EMPIRE
	for action in spaceship_board.vokron_directorate_action:
		_action_to_spaceship_type[action.action_type] = Enums.SpaceshipType.VOKRON_DIRECTORATE
	for action in spaceship_board.nautilaks_action:
		_action_to_spaceship_type[action.action_type] = Enums.SpaceshipType.NAUTILAKS
func set_artifacts():
	_artifact_random = _artifact_random.slice(0,ARTIFACT_SLOT)
	for type in _artifact_random:
		artifacts[type] = true
func set_actions():
	#公共行动
	var action_board = ConfigLoader.get_action_board_config(action_board_id)
	for action in action_board.actions:
		actions[action.action_type] = true
	#星舰行动
	var spaceship_board = ConfigLoader.get_spaceship_board_config(spaceship_board_id)
	for action in spaceship_board.gaia_federation_action:
		actions[action.action_type] = true
	for action in spaceship_board.eridani_empire_action:
		actions[action.action_type] = true
	for action in spaceship_board.vokron_directorate_action:
		actions[action.action_type] = true
	for action in spaceship_board.nautilaks_action:
		actions[action.action_type] = true
func take_action(type:Enums.ActionType)->bool:
	if actions.has(type) and actions[type]:
		actions[type] = false
		return true
	else:
		return false
func take_artifact(type:Enums.ArtifactType)->bool:
	if artifacts.has(type):
		artifacts[type] = false
		return true
	else:
		return false
func enter_spaceship(type:Enums.SpaceshipType,id:int)->Dictionary[Enums.IncomeType,int]:
	var award:Dictionary[Enums.IncomeType,int]
	if not spaceship_player[type].has(id):
		spaceship_player[type].append(id)
		award = ConfigLoader.get_spaceship_board_config(spaceship_board_id).get_reach_award(spaceship_player[type].size())
	return award
func refresh_action():
	for action in actions:
		actions[action] = true
func load_randoms(data:Dictionary):
	_artifact_random = data["artifact_random"]
#----------查询-------------
func get_spaceship_type_of_action(type:Enums.ActionType)->Enums.SpaceshipType:
	return _action_to_spaceship_type.get(type,-1)
#===============内部函数=================
func _random_set():
	_artifact_random.shuffle()
func _init_randoms():
	_artifact_random = ConfigLoader.get_artifacts()
