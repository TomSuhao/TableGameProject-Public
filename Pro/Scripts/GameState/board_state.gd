##作用：保存地图面板的所有信息，随机生成地图
##注意：map坐标为偏移坐标
##初始化后，由GameState控制是随机设置地图还是导入随机数设置地图
#================================
class_name BoardState
extends Resource
#================常量=============
const SECTOR_AMOUNT = 10
const INTERSPACE_AMOUNT = 10
const DEEPSPACE_AMOUNT = 8

#==============依赖===============

#================核心变量==========
@export var _tiles : Dictionary[Vector2i,Tile] ##key：地图坐标Vector2i value：瓦片dictionary
@export var federations:Dictionary[int,Array]##玩家宣布联邦的坐标数组字典 key：玩家id value:每个联邦建筑位置数组 Array[Array[Vector2i]]
#------------地图随机数------------
@export var _interspace_random : Array[int] ##分布随机数
@export var _sector_random:Array[int] ##分布随机数 前两个元素表示在中心位置
@export var _sector_rotate_random : Array[int] ##旋转随机数 1-6随机
@export var _deepspace_12_random : Array[int] ##正反随机数 0-1随机
@export var _deepspace_random : Array[int] ##分布随机数
@export var _deepspace_rotate_random : Array[int] ##旋转随机数0-2随机
@export var _faction_random :Array[Enums.PlanetType] ##种族随机排序，选择智械和主角会用到
#=================虚函数===========
func _init():
	_init_randoms()
#===============信号处理函数=========

#=============序列化函数============
func to_dict()->Dictionary:
	var tiles_to_dict = {}
	for key in _tiles:
		tiles_to_dict[key] = _tiles[key].to_dict()
	return {
		"radoms":{
			"sector_random" : _sector_random,
			"sector_rotate_random" : _sector_rotate_random,
			"deepspace_12_random" : _deepspace_12_random,
			"deepspace_random" : _deepspace_random,
			"deepspace_rotate_random" : _deepspace_rotate_random,
			"interspace_random" : _interspace_random,
			"faction_random": _faction_random
		},
		"tiles":tiles_to_dict,
		"federations":federations
	}

func from_dict(data:Dictionary):
	load_randoms(data["radoms"])
	for key in data["tiles"]:	
		_tiles[key] = Tile.new()
		_tiles[key].from_dict(data["tiles"][key])
	federations = data["federations"]
#==============核心函数=============
##根据输入的偏移坐标，顺时针旋转该坐标下的sector60度
func rotat_sector_60_map(pos: Vector2i):
	var sector_num = _in_which_sector_map(pos)-1
	if sector_num < 0:
		return
	var center = SectorConfig.POSITION[_sector_random.find(sector_num)]
	#1-2环旋转
	for i in range(1,3):
		var tile_array = _ring_offset(center,i)
		#更新旋转后cell的元素
		for tile in tile_array:
			var new_pos = HexCalculator.rotate_60_offset_clockwise(tile.map_position,center)
			_tiles[new_pos]  = tile
			tile.map_position = new_pos
func set_federation(id:int,array:Array[Vector2i]):
	federations[id].append(array.duplicate(true))
func set_statellites(id:int,array:Array[Vector2i]):
	for pos in array:
		_tiles[pos].set_satellite(id)
func set_statellite(id:int,pos:Vector2i,type:Tile.SatelliteType):
	_tiles[pos].set_satellite(id,type)
##导入随机数
func load_randoms(data:Dictionary):
	_sector_random = data["sector_random"]
	_sector_rotate_random = data["sector_rotate_random"]
	_deepspace_12_random = data["deepspace_12_random"]
	_deepspace_random = data["deepspace_random"]
	_deepspace_rotate_random = data["deepspace_rotate_random"]
	_interspace_random = data["interspace_random"]
	_faction_random = data["faction_random"]
##按照随机数设置地图面板
func set_map_board():
	_init_tiles()
	_set_sector()
	_set_deepspace()
	_set_interspace()


func add_federation(id:int,federation:Array[Vector2i]):
	if not federations.has(id):
		var array:Array[Array]
		federations[id] = array
	federations[id].append(federation.duplicate(true))
#-------------查询相关----------------
func get_federation(id:int)->Array[Array]:
	var array:Array[Array]
	if not federations.has(id):
		federations[id] = array
	return federations.get(id,array)
func get_tiles()->Dictionary[Vector2i,Tile]:
	return _tiles
##查询地图坐标对应的瓦片
func get_tile_at_map(pos:Vector2i)->Tile:
	return _tiles.get(pos)
##输入Sector序号，返回中心坐标
func get_sector_center(num:int)->Vector2i:
	return SectorConfig.POSITION[_sector_random.find(num)]
func get_spaceship_coords(type:Enums.SpaceshipType)->Vector2i:
	for coords in InterspaceConfig.POSITION:
		if _tiles[coords].get_spaceship() == type:
			return coords
	return Vector2i(0,0)
##查询玩家在地图上的建筑，返回一个带地图坐标的字典(坐标，建筑类型）
func get_building_on_map(id:int)->Dictionary[Vector2i,Enums.BuildingType]:
	var buildings:Dictionary[Vector2i,Enums.BuildingType]
	for pos in _tiles:
		var tile = _tiles[pos]
		if tile.has_player_building(id):
			buildings[pos] = tile.get_building()[id]
	return buildings
func get_special_satellite_on_map(id:int)->Array[Vector2i]:
	var satellites:Array[Vector2i]
	for pos in _tiles:
		var tile = _tiles[pos]
		if tile.has_owern_satellite(id) and tile._statellites[id] == Tile.SatelliteType.SPECIAL:
			satellites.append(pos)
	return satellites
func get_satellite_on_map(id:int)->Array[Vector2i]:
	var satellites:Array[Vector2i]
	for pos in _tiles:
		var tile = _tiles[pos]
		if tile.has_owern_satellite(id):
			satellites.append(pos)
	return satellites
##查询一个坐标周围2个内所有建筑坐标
func get_2radius_buildings_pos(pos:Vector2i)->Array[Vector2i]:
	var building_positions:Array[Vector2i]
	for i in range(0,3):
		var tiles = _ring_offset(pos,i)
		for tile in tiles:
			if tile.has_building():
				building_positions.append(tile.map_position)
	return building_positions
func is_building_in_federation(coords:Vector2i,id:int)->bool:
	for federation in get_federation(id):
		if federation.has(coords):
			return true
	return false
#==============内部函数=================
#------------随机设置初始地图---------
##随机设置分布旋转随机数
func _init_randoms():
	##表示第一个位置放的是random[0]号地图片
	_interspace_random = [0,1,2,3,4,5,6,7,8,9]##分布随机数
	_sector_random = [0,1,2,3,4,5,6,7,8,9]##分布随机数 前两个元素表示在中心位置
	_sector_rotate_random = [1,1,1,1,1,1,1,1,1,1]##旋转随机数 1-6随机
	_deepspace_12_random = [0,0,0,0,0,0,0,0] ##正反随机数 0-1随机
	_deepspace_random = [0,1,2,3,4,5,6,7]##分布随机数
	_deepspace_rotate_random  = [0,0,0,0,0,0,0,0]##旋转随机数0-2随机
	_faction_random = [0,1,2,3,4,5,6]##种族随机排序，选择智械和主角会用到
func _random_set():
	#random interspace
	var success = false
	while !success:
		_interspace_random.shuffle()
		success = _check_spaceship_map(
			InterspaceConfig.POSITION[_interspace_random.find(0)],
			InterspaceConfig.POSITION[_interspace_random.find(1)],
			InterspaceConfig.POSITION[_interspace_random.find(2)],
			InterspaceConfig.POSITION[_interspace_random.find(3)]
			)
	
	#random sector
	var sector_center_random:Array[int] = [0,1,2,3]
	var sector_outside_random:Array[int] = [0,1,2,3,4,5,6,7,8,9]
	sector_center_random.shuffle()
	sector_outside_random.shuffle()
	sector_outside_random.erase(sector_center_random[0])
	sector_outside_random.erase(sector_center_random[1])
	_sector_random = sector_center_random.slice(0,2)+sector_outside_random
	_sector_rotate_random.resize(0)
	for i in SECTOR_AMOUNT:
		_sector_rotate_random.append(randi_range(1,6))
	#random deepspace
	_deepspace_12_random.resize(0)
	_deepspace_rotate_random.resize(0)
	for i in DEEPSPACE_AMOUNT:
		_deepspace_12_random.append(randi_range(0,1))
		_deepspace_rotate_random.append(randi_range(0,2))
	_deepspace_random.shuffle()
	#random faction
	_faction_random.shuffle()
#初始化地图瓦片字典
func _init_tiles():
	#初始化sector内部的Tiles
	for i in SECTOR_AMOUNT:
		for radius in 3:
				var pos_array = HexCalculator.cube_ring_offset(SectorConfig.POSITION[i],radius)
				for pos in pos_array:
					var tile = Tile.new(pos)
					_tiles[pos] = tile
	#初始化interspace中的tile
	for i in INTERSPACE_AMOUNT:
		var tile = Tile.new(InterspaceConfig.POSITION[i])
		_tiles[InterspaceConfig.POSITION[i]] = tile
	#初始化deepspace中的tile
	for i in DEEPSPACE_AMOUNT:
		var axial_pos_array : Array[Vector2i]
		if i==0 or i==1:
			axial_pos_array = [Vector2i(-1,1),Vector2i(0,1),Vector2i(-1,2)]
		elif i==2:
			axial_pos_array = [Vector2i(1,-1),Vector2i(1,0),Vector2i(2,-1)]
		elif i==3:
			axial_pos_array = [Vector2i(0,-1),Vector2i(-1,0),Vector2i(-1,-1)]
		elif i==4:
			axial_pos_array = [Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]
		elif i==5:
			axial_pos_array = [Vector2i(-1,0),Vector2i(-1,1),Vector2i(-2,1)]
		else:
			axial_pos_array = [Vector2i(1,-1),Vector2i(0,-1),Vector2i(1,-2)]
		for pos in axial_pos_array:
			var global_pos = pos+HexCalculator.to_axial(DeepspaceConfig.POSITION[i])
			var tile = Tile.new(HexCalculator.to_offset(global_pos))
			_tiles[HexCalculator.to_offset(global_pos)] = tile
	
##根据随机数生成sector
func _set_sector():
	for i in SECTOR_AMOUNT:
		var sector = ConfigLoader.get_sector_config(_sector_random[i])
		#设置星球
		var planets = sector.planets
		for axial_pos in planets:
			var planet_axial_position = axial_pos+HexCalculator.to_axial(SectorConfig.POSITION[i])
			_tiles[HexCalculator.to_offset(planet_axial_position)].set_planet(planets[axial_pos])
	for num in  _sector_random.size():
		var times = _sector_rotate_random[num]
		for i in times:
			rotat_sector_60_map(SectorConfig.POSITION[i]) 
##根据随机数生成deepspace
func _set_deepspace():
	#前四次循环向下，后四次循环向上
	for i in DEEPSPACE_AMOUNT:
		var base_rotate = 3
		if i>=4:
			base_rotate =0
		var deepspace = ConfigLoader.get_deepspace_config(_deepspace_random[i])
		var planets = deepspace.get_planet(_deepspace_12_random[i])
		for axial_pos in planets:
			var rotate_pos = HexCalculator.rotate_60_axial_clockwise(axial_pos,Vector2i(0,0),base_rotate+_deepspace_rotate_random[i]*2)
			var new_pos = rotate_pos
			#根据放大三倍的坐标，移动到正确坐标
			if i==2:
				if rotate_pos == Vector2i(-1,-1):
					new_pos = Vector2i(1,-1)
				elif rotate_pos == Vector2i(-1,2):
					new_pos = Vector2i(1,0)
			elif i==3:
				if rotate_pos == Vector2i(-1,2):
					new_pos = Vector2i(-1,0)
				elif rotate_pos == Vector2i(2,-1):
					new_pos = Vector2i(0,-1)
			elif i==0 or i==1:				
				if rotate_pos == Vector2i(-1,-1):
					new_pos = Vector2i(-1,1)
				elif rotate_pos == Vector2i(2,-1):
					new_pos = Vector2i(0,1)	
			elif i==4:
				if rotate_pos == Vector2i(1,-2):
					new_pos = Vector2i(1,0)
				elif rotate_pos == Vector2i(-2,1):
					new_pos = Vector2i(0,1)
			elif i==5:
				if rotate_pos == Vector2i(1,-2):
					new_pos = Vector2i(-1,0)
				elif rotate_pos == Vector2i(1,1):
					new_pos = Vector2i(-1,1)
			else:
				if rotate_pos == Vector2i(1,1):
					new_pos = Vector2i(1,-1)
				elif rotate_pos == Vector2i(-2,1):
					new_pos = Vector2i(0,-1)
	
			var planet_axial_position = new_pos + HexCalculator.to_axial(DeepspaceConfig.POSITION[i])
			_tiles[HexCalculator.to_offset(planet_axial_position)].set_planet(planets[axial_pos])

##根据随机数生成interspace
func _set_interspace():
	for i in INTERSPACE_AMOUNT:
		var interspace = ConfigLoader.get_interspace_config(_interspace_random[i])
		match interspace.tile_type:
			Enums.TileType.PLANET:
				_tiles[InterspaceConfig.POSITION[i]].set_planet(interspace.planet_type)
			Enums.TileType.SPACESHIP:
				_tiles[InterspaceConfig.POSITION[i]].set_spaceship(interspace.spaceship_type)
#-------------------辅助计算函数-----------------------
##检查舰队分布是否合理
func _check_spaceship_map(a1:Vector2i,a2:Vector2i,a3:Vector2i,a4:Vector2i)->bool:
	var array = [a1,a2,a3,a4]
	for i in 3:
		for j in range(i+1,4):
			if HexCalculator.cal_distance_offset(array[i],array[j])<4:
				return false
	return true
##输入一个地图坐标，返回所在的sector，如果不在返回0
func _in_which_sector_map(pos:Vector2i)->int:
	for n in 10:
		if HexCalculator.cal_distance_offset(SectorConfig.POSITION[n],pos) <3:
			return _sector_random[n]+1
	return 0
##输入一个地图坐标，返回所在的deepspace，如果不在返回0
func _in_which_deepspace_map(pos:Vector2i)->int:
	for n in 8:
		if _in_which_sector_map(pos) == 0:
			if HexCalculator.cal_distance_offset(DeepspaceConfig.POSITION[n],pos) <3:
				return _deepspace_random[n]+1
	return 0
##偏移坐标中返回一个围绕中心的圆环坐标Tile字典数组
func _ring_offset(center:Vector2i,radius:int)->Array[Tile]:
	if radius ==0:
		return [_tiles[center]]
	var tile_array:Array[Tile]
	var pos_array = HexCalculator.cube_ring_offset(center,radius)
	for pos in pos_array:
		if _tiles.has(pos):
			tile_array.append(_tiles[pos])
	return tile_array
