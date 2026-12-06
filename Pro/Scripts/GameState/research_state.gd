##随机设置科技面板和城邦片
##初始化后，由GameState控制是随机设置科技板，还是导入随机数设置科技板
class_name ResearchState
extends Resource
#==========常数===============
const PUBLIC_TECH_SLOT = 9
const SPACESHIP_TECH_SLOT = 3
const SPACESHIP_FEDERATION_SLOT = 4
const ADVANCED_TECH_SLOT = 7
#===========核心变量============
@export var research_board_id:int
@export var federations:Dictionary[Enums.FederationType,int]##所有城邦片数量字典
@export var advanced_tech_tiles:Dictionary[Enums.TechTileType,bool]##高科状态字典，true为可用，false表示已被拿走
@export var reseach_level_5:Dictionary[Enums.ResearchType,bool]##科技5级状态字典，false表示不可用，已有人到达
@export var lost_miner_isbuild = false ##失落星球是否被建造
@export var terra_federation_istaken = false ##铲顶城邦片是否被拿走
#-----------科技面板随机数--------------
@export var _public_random:Array[Enums.TechTileType]##公共科技版随机数
@export var _spaceship_random:Array[Enums.TechTileType]##舰队科技版随机数
@export var _advanced_tech_random:Array[Enums.TechTileType]##高科随机数
@export var _addition_board_random:Array[Enums.AdditionTechBoardType]##额外高科条件随机
@export var _terra_federation_random:Array[Enums.FederationType]##随机城邦片放置到铲顶
@export var _spaceship_federation_random:Array[Enums.FederationType]##随机设置舰队联邦片
#------------辅助查询----------------------
@export var _tech_tiles_to_reserach_type:Dictionary[Enums.TechTileType,Enums.ResearchType]##科技版对应的科技字典
@export var _advance_tech_tiles_to_reserach_type:Dictionary[Enums.TechTileType,Enums.ResearchType]
@export var _tech_tiles_to_spaceship_type:Dictionary[Enums.TechTileType,Enums.SpaceshipType]
@export var _federation_to_spaceship_type:Dictionary[Enums.FederationType,Enums.SpaceshipType]
#===========虚函数==================
func _init() -> void:
	_init_randoms()
#=============序列化函数===============
func from_dict(data:Dictionary):
	load_randoms(data["randoms"])
	research_board_id = data["research_board_id"]
	federations = data["federations"]
	advanced_tech_tiles = data["advanced_tech_tiles"]
	reseach_level_5 = data["reseach_level_5"]
	lost_miner_isbuild = data["lost_miner_isbuild"]
	terra_federation_istaken = data["terra_federation_istaken"]
	set_auxiliary()
func to_dict()->Dictionary:
	return {
		"research_board_id":research_board_id,
		"federations":federations,
		"advanced_tech_tiles":advanced_tech_tiles,
		"reseach_level_5":reseach_level_5,
		"lost_miner_isbuild":lost_miner_isbuild,
		"terra_federation_istaken":terra_federation_istaken,
		"randoms":{
			"public_random":_public_random,
			"spaceship_random":_spaceship_random,
			"advanced_tech_random":_advanced_tech_random,
			"addition_board_random":_addition_board_random,
			"terra_federation_random":_terra_federation_random,
			"spaceship_federation_random":_spaceship_federation_random,
		}
	}
#==========核心函数===================
##导入随机数
func load_randoms(data:Dictionary):
	_public_random = data["public_random"]
	_spaceship_random = data["spaceship_random"]
	_advanced_tech_random = data["advanced_tech_random"]
	_addition_board_random = data["addition_board_random"]
	_terra_federation_random = data["terra_federation_random"]
	_spaceship_federation_random = data["spaceship_federation_random"]
func set_research_board():
	set_tech_tiles()
	set_federations()
##删减不需要的随机数，将高级科技板储存进字典
func set_auxiliary():
	##不会被覆盖的属性，需要考虑残留，必须先清空
	_advance_tech_tiles_to_reserach_type.clear()
	_tech_tiles_to_reserach_type.clear()
	_tech_tiles_to_spaceship_type.clear()
	_federation_to_spaceship_type.clear()
	
	for value in Enums.ResearchType.values():
		_tech_tiles_to_reserach_type[_public_random[value]] = value
		_advance_tech_tiles_to_reserach_type[_advanced_tech_random[value]] = value
	for value in Enums.SpaceshipType.values():
		if value == Enums.SpaceshipType.NAUTILAKS:
			continue
		_tech_tiles_to_spaceship_type[_spaceship_random[value]] = value
	for value in Enums.SpaceshipType.values():
		_federation_to_spaceship_type[_spaceship_federation_random[value]] = value
func set_tech_tiles():
	_public_random =  _public_random.slice(0,PUBLIC_TECH_SLOT)
	_spaceship_random = _spaceship_random.slice(0,SPACESHIP_TECH_SLOT)
	_advanced_tech_random = _advanced_tech_random.slice(0,ADVANCED_TECH_SLOT)
	_addition_board_random = _addition_board_random.slice(0,1)
	_terra_federation_random = _terra_federation_random.slice(0,1)
	_spaceship_federation_random = _spaceship_federation_random.slice(0,SPACESHIP_FEDERATION_SLOT)
	
	for value in Enums.ResearchType.values():
		reseach_level_5[value] = true
	for type in _advanced_tech_random:
		advanced_tech_tiles[type] = true
##将城邦片储存进字典
func set_federations():
	for type in _spaceship_federation_random:
		federations[type] = ConfigLoader.get_federation_config(type).amount
	var public_federation_array = ConfigLoader.get_federation_by_area_type(Enums.FederationArea.PUBILC)
	for type in public_federation_array:
		federations[type] = ConfigLoader.get_federation_config(type).amount
	##拿走铲顶的城邦片
	federations[_terra_federation_random[0]]-=1
	
	
##拿走城邦片，如果数量不够返回false
func take_federation(type:Enums.FederationType)->bool:
	if not federations.has(type):
		return false
	if federations.get(type)<=0:
		return false
	else:
		federations[type] -=1
		return true
func take_terra_federation()->bool:
	if not terra_federation_istaken:
		terra_federation_istaken = true
		return true
	else:
		return false
func build_lost_miner()->bool:
	if not lost_miner_isbuild:
		lost_miner_isbuild = true
		return true
	else:
		return false
##拿走高级科技板，如果不可用则返回失败
func take_advanced_tech_tile(type:Enums.TechTileType)->bool:
	if not advanced_tech_tiles.has(type):
		return false
	if advanced_tech_tiles[type]:
		advanced_tech_tiles[type] = false
		return true
	else:
		return false
#----------------查询函数---------------
##查询对应科技等级的配置
func get_tech_on_level(type:Enums.ResearchType,level:int)->ResearchLevelConfig:
	return ConfigLoader.get_research_board_config(research_board_id).get_level_tech(type,level)
##科技版对应的科技，返回科技类型，如果没有对应则返回-1
func get_research_type_of_tech_tile(type:Enums.TechTileType)->Enums.ResearchType:
	return _tech_tiles_to_reserach_type.get(type,-1)
func get_spaceship_type_of_tech_tile(type:Enums.TechTileType)->Enums.SpaceshipType:
	return _tech_tiles_to_spaceship_type.get(type,-1)
func get_research_type_of_advance_tech_tile(type:Enums.TechTileType)->Enums.ResearchType:
	return _advance_tech_tiles_to_reserach_type.get(type,-1)
func get_spaceship_type_of_federation(type:Enums.FederationType)->Enums.SpaceshipType:
	return _federation_to_spaceship_type.get(type,-1)
func get_terra_federation()->Enums.FederationType:
	return _terra_federation_random[0]
func get_level_3_award()->Dictionary[Enums.IncomeType,int]:
	return ConfigLoader.get_research_board_config(research_board_id).reach_level_3_award
func has_player_level_5(type:Enums.ResearchType):
	return not reseach_level_5[type]
func get_addition_tech_board()->AdditionTechBoardConfig:
	return ConfigLoader.get_addition_tech_board_config(_addition_board_random[0])
#=========内部函数====================
##随机设置科技板
func _random_set():
	_public_random.shuffle()
	_spaceship_random.shuffle()
	_advanced_tech_random.shuffle()
	_addition_board_random.shuffle()
	_terra_federation_random.shuffle()
	_spaceship_federation_random.shuffle()
func _init_randoms():
	_public_random = ConfigLoader.get_tech_tile_by_area_type(Enums.TechTileArea.PUBLIC_STANDARD_TECH)
	_spaceship_random = ConfigLoader.get_tech_tile_by_area_type(Enums.TechTileArea.SPACESHIP_STANDARD_TECH)
	_advanced_tech_random = ConfigLoader.get_tech_tile_by_area_type(Enums.TechTileArea.ADVANCED_TECH)
	_addition_board_random = ConfigLoader.get_addition_tech_boards()
	_terra_federation_random = ConfigLoader.get_federation_by_area_type(Enums.FederationArea.PUBILC)
	_spaceship_federation_random = ConfigLoader.get_federation_by_area_type(Enums.FederationArea.SPACESHIP)
