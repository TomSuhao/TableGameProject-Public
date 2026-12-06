class_name MapSystem

#======核心函数===========
#--------validator--------
static func validate_rotate_60(map:BoardState,coords:Vector2i)->bool:
	return map._in_which_sector_map(coords)>0
static func validate_confirm_map(map:BoardState)->bool:
	return calculate_neibour_planet(map).size()==0
#--------calculator---------
static func calculate_neibour_planet(map:BoardState)->Array[Vector2i]:
	var array:Array[Vector2i]
	for pos in map.get_tiles():
		var tile = map.get_tiles()[pos]
		if tile._tile_type == Enums.TileType.PLANET:
			var planet = tile.get_planet()
			for neibour in map._ring_offset(pos,1):
				if PlanetConfig.PLANET_CYCLE.has(planet) and planet == neibour.get_planet():
					if not array.has(pos):
						array.append(pos)
					if not array.has(neibour.map_position):
						array.append(neibour.map_position)
	return array
static func calculate_player_type_count(player:PlayerState,map:BoardState)->Array[Enums.PlanetType]:
	var array:Array[Enums.PlanetType]
	var buildings = map.get_building_on_map(player.player_id)
	for pos in buildings:
		if buildings[pos] != Enums.BuildingType.GAIAFORMER and map.get_tiles()[pos].has_owner_building(player.player_id):
			var planet = map.get_tiles()[pos].get_planet()
			if not array.has(planet):
				array.append(planet)
	for type in player.artifacts:
		for effect in ConfigLoader.get_artifact_config(type).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
				effect = effect as SpecialMinerConfig
				if effect.place_type == SpecialMinerConfig.MinerPlaceType.ON_BOARD:
					var planet = effect.specific_planet_type
					if not array.has(planet):
						array.append(planet)
	return array
static func calculate_specific_type_count(player:PlayerState,map:BoardState,planet_type:Enums.PlanetType)->int:
	var count = 0
	var buildings = map.get_building_on_map(player.player_id)
	for pos in buildings:
		if buildings[pos] != Enums.BuildingType.GAIAFORMER and map.get_tiles()[pos].has_owner_building(player.player_id):
			if planet_type == map.get_tiles()[pos].get_planet():
				count += 1
	for type in player.artifacts:
		for effect in ConfigLoader.get_artifact_config(type).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
				effect = effect as SpecialMinerConfig
				if effect.place_type == SpecialMinerConfig.MinerPlaceType.ON_BOARD:
					if planet_type == effect.specific_planet_type:
						count += 1
	return count
static func calculate_player_sector_count(player:PlayerState,map:BoardState)->Array[int]:
	var array:Array[int]
	var buildings = map.get_building_on_map(player.player_id)
	for pos in buildings:
		if buildings[pos] != Enums.BuildingType.GAIAFORMER:
			var sector = map._in_which_sector_map(pos)
			if not array.has(sector) and sector != 0:
				array.append(sector)
	return array
static func calculate_player_deepspace_count(player:PlayerState,map:BoardState)->Array[int]:
	var array:Array[int]
	var buildings = map.get_building_on_map(player.player_id)
	for pos in buildings:
		if buildings[pos] != Enums.BuildingType.GAIAFORMER:
			var sector = map._in_which_deepspace_map(pos)
			if not array.has(sector) and sector != 0:
				array.append(sector)
	return array
##查询玩家建筑数量，返回建筑数量：
static func calculate_player_building_count(player:PlayerState,map:BoardState)->int:
	var buildings = map.get_building_on_map(player.player_id)
	var count:int = 0
	for pos in buildings:
		if buildings[pos] != Enums.BuildingType.GAIAFORMER:
			count += 1
	for type in player.artifacts:
		for effect in ConfigLoader.get_artifact_config(type).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
				effect = effect as SpecialMinerConfig
				if effect.place_type == SpecialMinerConfig.MinerPlaceType.ON_BOARD:
					count += 1
	return count
static func calculate_player_miner_count(player:PlayerState,map:BoardState)->int:
	var buildings = map.get_building_on_map(player.player_id)
	var count:int = 0
	for pos in buildings:
		if buildings[pos] == Enums.BuildingType.MINER or buildings[pos] == Enums.BuildingType.LOSTMINER:
			count += 1
	for type in player.artifacts:
		for effect in ConfigLoader.get_artifact_config(type).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
				effect = effect as SpecialMinerConfig
				if effect.place_type == SpecialMinerConfig.MinerPlaceType.ON_BOARD:
					count += 1
	return count
static func calculate_player_trading_center_count(player:PlayerState,map:BoardState)->int:
	var buildings =  map.get_building_on_map(player.player_id)
	var count:int = 0
	for pos in buildings:
		if buildings[pos] == Enums.BuildingType.TRADING_CENTER :
			count += 1
	return count
static func calculate_player_research_lab_count(player:PlayerState,map:BoardState)->int:
	var buildings = map.get_building_on_map(player.player_id)
	var count:int = 0
	for pos in buildings:
		if buildings[pos] == Enums.BuildingType.RESEARCH_LAB :
			count += 1
	return count
static func calculate_player_big_building_count(player:PlayerState,map:BoardState)->int:
	var buildings =  map.get_building_on_map(player.player_id)
	var count:int = 0
	for pos in buildings:
		if (
			buildings[pos] == Enums.BuildingType.ACADEMIES_LEFT
			or buildings[pos] == Enums.BuildingType.PLANETARY_INSTITUE
			or buildings[pos] == Enums.BuildingType.ACADEMIES_RIGHT
		):
			count += 1
	return count
##查询一个位置离玩家建筑最近距离
static func calculate_player_distance_from_player_building(player:PlayerState,map:BoardState,pos:Vector2i)->int:
	var distance:int = 100
	var buildings = map.get_building_on_map(player.player_id)
	var special_satellites = map.get_special_satellite_on_map(player.player_id)
	var gaiaformer_expand = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_gaiaformer_expend():
			gaiaformer_expand = true
			continue
	for building_pos in buildings:
		if buildings[building_pos] !=Enums.BuildingType.GAIAFORMER or gaiaformer_expand:
			distance = mini(distance,HexCalculator.cal_distance_map(pos,building_pos))
	var special_satellite_navi = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_satellite_navi_point():
			special_satellite_navi = true
	if special_satellite_navi:
		for coords in special_satellites:
			distance = mini(distance,HexCalculator.cal_distance_map(pos,coords))
	return distance
##查询玩家大建筑之间最远距离
static func calculat_player_farthest_distance_between_big_building(player:PlayerState,map:BoardState)->int:
	var distance = 0
	if calculate_player_big_building_count(player,map)<2 or player.is_building_available(Enums.BuildingType.PLANETARY_INSTITUE):
		return distance
	else:
		var buildings = map.get_building_on_map(player.player_id)
		var planetary_institue_pos:Vector2i
		var academies_pos_array:Array[Vector2i]
		for pos in buildings:
			if  (
				buildings[pos] == Enums.BuildingType.ACADEMIES_LEFT
				or buildings[pos] == Enums.BuildingType.ACADEMIES_RIGHT
			):
				academies_pos_array.append(pos)
			if buildings[pos] == Enums.BuildingType.PLANETARY_INSTITUE:
				planetary_institue_pos = pos
		for i in academies_pos_array.size():
				distance = maxi(distance,HexCalculator.cal_distance_map(academies_pos_array[i],planetary_institue_pos))
		return distance
##查询玩家卫星数量
static func calculate_statellite_count(player:PlayerState,map:BoardState)->int:
	var count:int  = 0
	for pos in map.get_tiles():
		var tile = map.get_tiles()[pos]
		if tile._statellites.has(player.player_id):
			count+=1
	return count
##查询玩家联邦内建筑数量
static func calculate_player_buildings_count_in_federation(player:PlayerState,map:BoardState)->int:
	var count:int =0
	var cache:Array[Vector2i]
	for building in map.get_building_on_map(player.player_id):
		for federation in map.get_federation(player.player_id):
			for pos in federation:
				if pos == building and not cache.has(pos):
					count +=1
					cache.append(pos)
	
	return count
static func has_neibour_2radius(player:PlayerState,map:BoardState,coords:Vector2i)->bool:
	##ai测试调整
	#return true
	for tile_pos in map.get_2radius_buildings_pos(coords):
		for id in map.get_tiles()[tile_pos]._buildings:
			if map.get_tiles()[tile_pos]._buildings[id] != Enums.BuildingType.GAIAFORMER and id != player.player_id:
				return true
	return false

#static func calculate
#---------excutor----------
static func apply_rotate_60(map:BoardState,coords:Vector2i)->bool:
	if not validate_rotate_60(map,coords):
		return false
	map.rotat_sector_60_map(coords)
	return true
static func apply_confirm_map(game:GameState)->bool:
	if not validate_confirm_map(game._board_state):
		return false
	game._round_state.is_phase_triggered = true
	return true
static func apply_gaia_phase(map:BoardState):
	for coords in map.get_tiles():
		var tile = map.get_tile_at_map(coords)
		if tile.get_planet() == Enums.PlanetType.PURPLE and tile.has_building():
			if tile.get_building()[tile._owner_id] == Enums.BuildingType.GAIAFORMER:
				tile.set_planet(Enums.PlanetType.GREEN)
##添加建筑的时候如果挨着联邦，则并入联邦
static func apply_add_building(player:PlayerState,map:BoardState,coords:Vector2i):
	var federation = map.get_federation(player.player_id)
	for n in range(federation.size()-1,-1,-1):
		for pos in federation[n]:
			if HexCalculator.cal_distance_offset(pos,coords)==1:
				var buildings =  FederationSystem.get_building_cluster(player,map,coords)
				for building in buildings:
					if not federation[n].has(building):
						federation[n].append(building)
				return 
