##作用存储玩家信息，进行简单内部状态验证和操作
##执行玩家Command
#===========================
class_name PlayerState
extends Resource
#===========枚举=============
enum PowerType{
	NORMAL,
	SPECIAL,
}
#============常数================
const CREDITS_UPPER_LIMIT = 30
const ORE_UPPER_LIMIT = 15
const KNOWLEDGE_UPPER_LIMIT = 15
#=============核心属性=============
@export var player_id:int
@export var resources:Dictionary[Enums.ResourceType,int] = {
	Enums.ResourceType.CREDITS:0,
	Enums.ResourceType.ORE:0,
	Enums.ResourceType.KNOWLEDGE:0,
	Enums.ResourceType.QIC:0,
	Enums.ResourceType.VP:0
}##资源数值
@export var powers:Dictionary[Enums.PowerArea,Dictionary] = {
	Enums.PowerArea.POWER1:{PowerType.NORMAL:0,PowerType.SPECIAL:0},
	Enums.PowerArea.POWER2:{PowerType.NORMAL:0,PowerType.SPECIAL:0},
	Enums.PowerArea.POWER3:{PowerType.NORMAL:0,PowerType.SPECIAL:0},
	Enums.PowerArea.POWER_GAIA:{PowerType.NORMAL:0,PowerType.SPECIAL:0},
}##能量资源数值
@export var research_level:Dictionary[Enums.ResearchType,int] = {
	Enums.ResearchType.TERRAFORMING:0,
	Enums.ResearchType.NAVIGATION:0,
	Enums.ResearchType.ARTIFICIAL_INTELLIGENCE:0,
	Enums.ResearchType.GAIA_PROJECT:0,
	Enums.ResearchType.ECONOMY:0,
	Enums.ResearchType.SCIENCE:0,
} ##科技水平
@export var planet_terraforming:Dictionary[Enums.PlanetType,int] = {
	Enums.PlanetType.BLUE:0,
	Enums.PlanetType.RED:0,
	Enums.PlanetType.ORANGE:0,
	Enums.PlanetType.YELLOW:0,
	Enums.PlanetType.BROWN:0,
	Enums.PlanetType.GREY:0,
	Enums.PlanetType.WHITE:0,
	Enums.PlanetType.CYAN:3,
	Enums.PlanetType.PINK:-1,
	Enums.PlanetType.PURPLE:-1,
	Enums.PlanetType.GREEN:1,
	Enums.PlanetType.BLACK:-1,
	
}##星球改造水平，-1表示无法改造
@export var score_breakdown:Dictionary[Enums.ScoringType,int]={
	Enums.ScoringType.BEGIN_SCORE:0,
	Enums.ScoringType.FINAL_SCORE:0,
	Enums.ScoringType.ROUND_SCORE:0,
	Enums.ScoringType.RESEARCH_LEVEL:0,
	Enums.ScoringType.REMAINING_RESOURCE:0,
	Enums.ScoringType.ROUND_BOOSTER:0,
	Enums.ScoringType.FEDERATION:0,
	Enums.ScoringType.ARTIFACT:0,
	Enums.ScoringType.STANDARD_TECH:0,
	Enums.ScoringType.ADVANCED_TECH:0,
	Enums.ScoringType.QIC_ACTION:0,
	Enums.ScoringType.TECH_LEVEL_GAIN:0,
	Enums.ScoringType.CYAN_COLONIZED:0,
	Enums.ScoringType.FACTION_ABILITY:0,
	Enums.ScoringType.PASSIVE_POWER_CHARGE:0,
	Enums.ScoringType.ENTER_SPACESHIP:0,	
}#得分细节
@export var tech_tiles:Dictionary[Enums.TechTileType,bool] ##key:科技版类型 value:是否有效被覆盖，true为可用
@export var artifacts:Array[Enums.ArtifactType]##圣物
@export var actions:Dictionary[Enums.ActionType,bool]##key 行动类型 value:是否可用，true可用
@export var federations:Array[Vector2i]##城邦片数组内嵌的数组只有两个元素 [0]:Enums.FederationType [1]:bool 是否有效，true为可用
@export var faction:Enums.FactionType = Enums.FactionType.NONE ##玩家种族id
@export var abilities:Array[int] ##已拥有能力数组
@export var exchanges:Array[int] = [0,1,2,3,4,5,6,7,8] ##已解锁的自由行动能力
@export var booster:Array[Enums.BoosterType] ##持有的助推板
@export var spaceship:Array[Enums.SpaceshipType]##已经进入的舰队
@export var buildings_isbuild:Dictionary[Enums.BuildingType,Array]={
	Enums.BuildingType.MINER:ConfigLoader.get_building_config(Enums.BuildingType.MINER).get_building_isbuild_array(),
	Enums.BuildingType.TRADING_CENTER:ConfigLoader.get_building_config(Enums.BuildingType.TRADING_CENTER).get_building_isbuild_array(),
	Enums.BuildingType.RESEARCH_LAB:ConfigLoader.get_building_config(Enums.BuildingType.RESEARCH_LAB).get_building_isbuild_array(),
	Enums.BuildingType.ACADEMIES_LEFT:ConfigLoader.get_building_config(Enums.BuildingType.ACADEMIES_LEFT).get_building_isbuild_array(),
	Enums.BuildingType.PLANETARY_INSTITUE:ConfigLoader.get_building_config(Enums.BuildingType.PLANETARY_INSTITUE).get_building_isbuild_array(),
	Enums.BuildingType.GAIAFORMER:ConfigLoader.get_building_config(Enums.BuildingType.GAIAFORMER).get_building_isbuild_array(),
}##建筑是否建造
@export var gaia_available:Array[bool] = ConfigLoader.get_building_config(Enums.BuildingType.GAIAFORMER).get_building_isbuild_array()##盖亚机是否解锁
@export var gaia_in_gaia_power:int =0 ##盖亚机在盖亚区里的数量
@export var faction_state:Dictionary##种族特殊数据保存
#==============序列化==============
func to_dict()->Dictionary:
	return {
		"player_id":player_id,
		"resources":resources,
		"powers":powers,
		"research_level":research_level,
		"planet_terraforming":planet_terraforming,
		"score_breakdown":score_breakdown,
		"tech_tiles":tech_tiles,
		"artifacts":artifacts,
		"actions":actions,
		"federations":federations,
		"faction":faction,
		"abilities":abilities,
		"exchanges":exchanges,
		"booster":booster,
		"spaceship":spaceship,
		"buildings_isbuild":buildings_isbuild,
		"gaia_available":gaia_available,
		"gaia_in_gaia_power":gaia_in_gaia_power,
		"faction_state":faction_state
	}
func from_dict(data:Dictionary):
	player_id = data["player_id"]
	resources = data["resources"]
	powers = data["powers"]
	research_level = data["research_level"]
	planet_terraforming = data["planet_terraforming"]
	score_breakdown = data["score_breakdown"]
	tech_tiles = data["tech_tiles"]
	artifacts = data["artifacts"]
	actions = data["actions"]
	federations = data["federations"]
	faction = data["faction"]
	abilities = data["abilities"]
	exchanges = data["exchanges"]
	booster = data["booster"]
	spaceship = data["spaceship"]
	buildings_isbuild = data["buildings_isbuild"]
	gaia_available = data["gaia_available"]
	gaia_in_gaia_power = data["gaia_in_gaia_power"]
	faction_state = data["faction_state"]
	
#===============核心函数=============
#----------资源相关---------------
func add_resource(type:Enums.ResourceType,num:int):
	if type == Enums.ResourceType.CREDITS:
		resources[type] = clampi(resources[type]+num,0,CREDITS_UPPER_LIMIT)
	elif type == Enums.ResourceType.ORE:
		resources[type] = clampi(resources[type]+num,0,ORE_UPPER_LIMIT)
	elif type == Enums.ResourceType.KNOWLEDGE:
		resources[type] = clampi(resources[type]+num,0,KNOWLEDGE_UPPER_LIMIT) 
	else:
		resources[type] += num
func add_power(area:Enums.PowerArea,num:int,power_type:PowerType= PowerType.NORMAL):
	powers[area][power_type] += num
##减少资源，如果资源不够返回false
func remove_resource(type:Enums.ResourceType,num:int)->bool:
	if num>resources[type]:
		return false
	else:
		resources[type] -= num
		return true	
func remove_power(area:Enums.PowerArea,num:int,power_type:PowerType= PowerType.NORMAL)->bool:
	if num> powers[area][power_type]:
		return false
	else:
		powers[area][power_type]-=num
		return true
#------------舰队相关-----------------
##进入舰队（不做深度可行性验证）
func enter_spaceship(type:Enums.SpaceshipType)->bool:
	if spaceship.size()<3 and not spaceship.has(type):
		spaceship.append(type)
		return true
	else:
		return false
#------------建筑相关------------------
##放置建筑（不做可行性验证）放置大学的时候需要选择左大学还是右大学 返回是否有建筑放置
func place_building(type:Enums.BuildingType,)->bool:
	if type == Enums.BuildingType.ACADEMIES_LEFT:
		if not buildings_isbuild[type][0]:
			buildings_isbuild[type][0] = true
			return true
	elif type == Enums.BuildingType.ACADEMIES_RIGHT:
		if not buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][1]:
			buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][1] = true
			return true
	elif type == Enums.BuildingType.GAIAFORMER:
		if _is_gaia_available():
			if _toggle_first_false(buildings_isbuild[type]):
				return true
	else:
		if _toggle_first_false(buildings_isbuild[type]):
			return true
	return false
##收回建筑，返回是否有建筑回收,回收大学的时候需要选择左大学还是右大学
func withdraw_building(type:Enums.BuildingType)->bool:
	if type == Enums.BuildingType.ACADEMIES_LEFT:
		if  buildings_isbuild[type][0]:
			buildings_isbuild[type][0] = false
			return true
	elif type == Enums.BuildingType.ACADEMIES_RIGHT:
		if buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][1]:
			buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][1] = false
			return true
	else:
		if _toggle_last_true(buildings_isbuild[type]):
			return true
	return false
func unlock_gaiaformer()->bool:
	if _toggle_first_false(gaia_available):
		return true
	return false
#------------助推板相关----------------
##选择助推板（不做可行性验证）
func choose_booster(type:Enums.BoosterType):
	booster.clear()
	booster.append(type) 
#-------------科技相关------------------
##升级科技（需要配置科技上限）
func advance_level(type:Enums.ResearchType):
	research_level[type] +=1
##获得科技板
func gain_tech_tile(type:Enums.TechTileType)->bool:
	if not tech_tiles.has(type):
		tech_tiles[type] = true
		return true
	else:
		return false
##覆盖普通科技版(通过配置查询是否是高级科技板）
func cover_tech_tile(type:Enums.TechTileType)->bool:
	if tech_tiles.has(type):
		tech_tiles[type] = false
		return true
	else:
		return false
#-------------行动相关---------------------
##执行一个行动
func take_action(type:Enums.ActionType)->bool:
	if actions.has(type) and actions[type]:
		actions[type] = false
		return true
	else:
		return false
##获得一个行动
func gain_action(type:Enums.ActionType)->bool:
	if actions.has(type):
		return false
	actions[type] = true
	return true
##删除一个行动
func remove_action(type:Enums.ActionType)->bool:
	if actions.has(type):
		actions.erase(type)
		return true
	else:
		return false
func refresh_action():
	for action in actions:
		actions[action] = true

#----------------城邦片相关---------------
##获得一个城邦片
func gain_federation(type:Enums.FederationType):
	federations.append(Vector2i(type,ConfigLoader.get_federation_config(type).is_available))
##翻面一个城邦片，失败则返回false
func flip_federation()->bool:
	for n in federations.size():
		if federations[n][1]:
			federations[n][1] = false
			return true
	return false
#--------------圣物相关--------------------
func gain_artifact(type:Enums.ArtifactType)->bool:
	if not artifacts.has(type):
		artifacts.append(type)
		return true
	else:
		return false
#-------------得分相关----------------
##仅更新得分细分
func change_score_breakdown(type:Enums.ScoringType,num:int)->bool:
	if score_breakdown.has(type):
		score_breakdown[type] += num
		return true
	else:
		return false
#-------------能力相关---------------
func add_ability(id:int)->bool:
	if not abilities.has(id):
		abilities.append(id)
		return true
	return false

func remove_ability(id:int)->bool:
	if abilities.has(id):
		abilities.erase(id)
		return true
	return false
#---------自由行动相关------------------
func add_exchange(id:int)->bool:
	if not exchanges.has(id):
		exchanges.append(id)
		return true
	return false

func remove_exchange(id:int)->bool:
	if exchanges.has(id):
		exchanges.erase(id)
		return true
	return false
#-------------查询相关------------------
func get_faction()->FactionConfig:
	return ConfigLoader.get_faction_config(faction)
func get_abilities()->Array[AbilityConfig]:
	var array:Array[AbilityConfig]
	for id in abilities:
		array.append(ConfigLoader.get_ability_config(id))
	return array
##查询能量总数，排除盖亚区能量豆
func get_power_count()->int:
	var count:int = 0
	for area in powers:
		if area == Enums.PowerArea.POWER_GAIA:
			continue
		else:
			for type in powers[area]:
				count += powers[area][type]
	return count
func get_power_count_in_area(area:Enums.PowerArea)->Array[int]:
	var array:Array[int]
	for type in powers[area]:
		array.append(powers[area][type])
	return array
##查询资源数量，如果查询能量豆数量，则返回不在盖亚去的能量豆
func get_resource_count(type:Enums.ResourceType)->int:
	if type == Enums.ResourceType.POWER:
		return get_power_count()
	else:
		return resources[type]
##查询科技水平
func get_research_level(type:Enums.ResearchType)->int:
	return research_level[type]
##查询该类型建筑数量是否还有剩余可建造
func is_building_available(type:Enums.BuildingType)->bool:
	if type == Enums.BuildingType.LOSTMINER:
		return true
	elif type == Enums.BuildingType.GAIAFORMER:
		return _is_gaia_available()
	elif type == Enums.BuildingType.ACADEMIES_LEFT:
		return not buildings_isbuild[type][0]
	elif type == Enums.BuildingType.ACADEMIES_RIGHT:
		return not buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][1]
	else:
		for isbuilding in buildings_isbuild[type]:
			if not isbuilding:
				return true
		return false
func get_gaia_available_count()->int:
	var active_gaia = 0
	var isbuild_gaia = 0
	for n in buildings_isbuild[Enums.BuildingType.GAIAFORMER]:
		if n:
			isbuild_gaia +=1
	for n in gaia_available:
		if n:
			active_gaia += 1
	if active_gaia>isbuild_gaia:
		return active_gaia-isbuild_gaia
	else:
		return 0
func get_gaia_count()->int:
	var count = 0
	for n in gaia_available:
		if n:
			count += 1
	return count
func get_federation_available_count()->int:
	var count = 0
	for fede in federations:
		if fede[1]:
			count += 1
	return count
func get_standard_tech_tile_available_count()->int:
	var count = 0
	for type in tech_tiles:
		if ConfigLoader.get_tech_tile_config(type).tech_tile_area != Enums.TechTileArea.ADVANCED_TECH:
			if tech_tiles[type]:
				count += 1
	return count
func has_federation(type:Enums.FederationType)->bool:
	for fede in federations:
		if fede[0] == type:
			return true
	return false

#==============内部函数================
#-----------计算辅助------------------
##将数组第一个false切换,如果数组全部都是true，返回失败
func _toggle_first_false(array:Array)->bool:
	for n in array.size():
		if not array[n]:
			array[n] = true
			return true
	return false
##将数组最后一个true切换，如果数组全是false，返回失败
func _toggle_last_true(array:Array)->bool:
	for n in array.size():
		if not array[n] and n>0 :
			array[n-1] = false
			return true
		elif n==array.size()-1 and array[n]:
			array[n] = false
			return true
	return false
#-------------状态计算-------------------
##摧毁盖亚机,返回是否有可用盖亚机摧毁
func _destroy_gaia()->bool:
	if _is_gaia_available():
		return _toggle_last_true(gaia_available)
	else:
		return false
##是否有可用盖亚机
func _is_gaia_available()->bool:
	var active_gaia = 0
	var isbuild_gaia = 0
	for n in buildings_isbuild[Enums.BuildingType.GAIAFORMER]:
		if n:
			isbuild_gaia +=1
	for n in gaia_available:
		if n:
			active_gaia += 1
	if active_gaia>isbuild_gaia:
		return true
	else:
		return false
