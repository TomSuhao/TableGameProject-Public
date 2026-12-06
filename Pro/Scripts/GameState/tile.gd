##作用：表示地图上一个瓦片
class_name Tile
extends Resource
#=========枚举===============
enum SatelliteType{
	NORMAL,
	SPECIAL,#蜂人特殊卫星
}
enum SpecialTokenType{
	POWER_RING,
}
#=========核心属性============
@export var _tile_type:Enums.TileType
@export var _planet_type:Enums.PlanetType
@export var _buildings:Dictionary[int,Enums.BuildingType]##key：玩家id value：建筑类型
@export var _owner_id:int
@export var _spaceship_type:Enums.SpaceshipType
@export var _statellites:Dictionary[int,SatelliteType]##key：玩家id value：卫星类型
@export var map_position:Vector2i
@export var _special_token:Dictionary[int,SpecialTokenType]
#===========序列化函数============
func from_dict(data:Dictionary)->void:
	map_position = data["map_position"]
	_tile_type = data["tile_type"]
	_planet_type = data["planet_type"]
	_buildings = data["buildings"]
	_spaceship_type = data["spaceship_type"]
	_statellites = data["statellites"]
	_owner_id = data["owner_id"]
	_special_token = data["special_token"]
	
func _init(pos:Vector2i = Vector2i(0,0)) -> void:
	map_position = pos
	_tile_type = Enums.TileType.SPACE

func to_dict()->Dictionary:
	return {
		"tile_type": _tile_type,
		"planet_type":_planet_type,
		"buildings":_buildings,
		"spaceship_type":_spaceship_type,
		"special_token":_special_token,
		"statellites":_statellites,
		"map_position":map_position,
		"owner_id":_owner_id
	}
#----------------查询函数-----------------
##获得建筑信息(建筑类型，玩家id),如果没有建筑则返回（-1,-1）
func get_building()->Dictionary[int,Enums.BuildingType]:
	if _tile_type != Enums.TileType.PLANET or not has_building():
		return {-1:-1}
	else:
		return _buildings
func has_player_building(id:int)->bool:
	return _buildings.has(id)
func has_building()->bool:
	return not _buildings.is_empty()
func has_owner_building(id:int)->bool:
	if has_building():
		return _owner_id == id
	else:
		return false
func has_satellite()->bool:
	return not _statellites.is_empty()
##获取星球类型，没有星球则返回-1
func get_planet()->Enums.PlanetType:
	if _tile_type != Enums.TileType.PLANET:
		return -1
	else:
		return _planet_type
##查询舰队类型，没有舰队则返回-1
func get_spaceship()->Enums.SpaceshipType:
	if _tile_type != Enums.TileType.SPACESHIP:
		return -1
	else:
		return _spaceship_type
func has_owern_satellite(id:int)->bool:
	if has_satellite():
		return _statellites.has(id)
	else:
		return false
#==============核心函数======================
func set_spaceship(type:Enums.SpaceshipType)->bool:
	if _tile_type !=Enums.TileType.SPACE:
		return false
	_spaceship_type = type
	_tile_type = Enums.TileType.SPACESHIP
	return true

func set_planet(type:Enums.PlanetType)->bool:
	if _tile_type ==Enums.TileType.SPACESHIP:
		return false
	_planet_type = type
	_tile_type = Enums.TileType.PLANET
	return true
	
func set_building(type:Enums.BuildingType,id:int):
		if not has_building():
			_owner_id = id
		_buildings[id] = type
func set_satellite(id:int,type:SatelliteType = SatelliteType.NORMAL)->bool:
	if _statellites.has(id) or _tile_type!=Enums.TileType.SPACE:
		return false
	else:
		_statellites[id] = type
		return true
func set_special_token(type:SpecialTokenType,id:int):
	_special_token[id] = type
	
