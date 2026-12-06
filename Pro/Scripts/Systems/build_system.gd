##建造系统工具函数类
class_name BuildSystem
#=======常数===============
const Q_BOOST = 2
const TC_NEIBOUR_FREE = 3
const CYAN_SCORE=6
const SPACESHIP_SCORE = 5
#=======核心函数===========
#-------validator-------
static func validate_build(
	player:PlayerState,
	map:BoardState,
	research:ResearchState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext,
	cost_ctx:BuildCostContext = BuildCostContext.new()
	)->bool:
	
	if map.get_tiles()[coords].has_owner_building(player.player_id):
		return validate_upgrade(player,map,research,type,coords,ctx,cost_ctx)
	else:
		if type == Enums.BuildingType.MINER or type == Enums.BuildingType.LOSTMINER:
			return validate_build_miner(player,map,research,type,coords,ctx,cost_ctx)
		elif type == Enums.BuildingType.GAIAFORMER:
			return validate_build_gaiaformer(player,map,research,type,coords,ctx,cost_ctx)
	return false
		

static func validate_build_miner(
	player:PlayerState,
	map:BoardState,
	research:ResearchState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext,
	cost_ctx:BuildCostContext = BuildCostContext.new()
	)->bool:
	
	var target_tiles = map.get_tile_at_map(coords)
	
	
	##验证是否被占据
	var place_allowed = false
	if  target_tiles.has_building():
		if target_tiles.has_owner_building(player.player_id):
			return false
		if target_tiles.get_building()[target_tiles._owner_id] == Enums.BuildingType.GAIAFORMER:
			return false
		for ability in player.get_abilities():
			if ability.override_place_miner_occupy(player,target_tiles):
				place_allowed = true
				break
		if not place_allowed:
			return false
	
	cost_ctx.building_type = type
	var action_cost:Dictionary[Enums.ResourceType,int]
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
		Enums.PendingSourceType.TECH_TILE:
			ConfigLoader.get_tech_tile_config(ctx.subtype).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.RESEARCH_LEVEL:
			research.get_tech_on_level(ctx.subtype,ctx.value).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.FEDERATION:
			ConfigLoader.get_federation_config(ctx.subtype).get_build_enhance(cost_ctx)
	##判断建筑种类
	if cost_ctx.building_type != type:
		return false
	##判断是否有足够建筑
	if not player.is_building_available(type) :
		return false
	##判断是否在太空建
	if cost_ctx.place_type == SpecialMinerConfig.MinerPlaceType.ON_SPACE:
		if target_tiles._tile_type != Enums.TileType.SPACE:
			return false
	##判断是否有卫星
		if target_tiles.has_satellite():
			return false
	##判断是否有星球
	else:
		if type == Enums.BuildingType.LOSTMINER:
			return false
		var planet = target_tiles.get_planet()
		if planet == -1:
			return false
	
	
	##判断是否指定星球，若无则无法改造星球不能建造
		if cost_ctx.place_type == SpecialMinerConfig.MinerPlaceType.SPECIFIC_PLANET:
			if planet != cost_ctx.specific_planet or place_allowed:
				return false
		else:
			##如果是粉星，可以炸机
			if planet == Enums.PlanetType.PINK and player.is_building_available(Enums.BuildingType.GAIAFORMER):
				pass
			elif player.planet_terraforming[planet] == -1 and not place_allowed:
				return false
	
	
	##计算花费
	var cost = calculate_miner_cost(player,map,coords,research,cost_ctx)
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		if not ResourceSystem.validate_resource_spend(player,resource,cost[resource]):
			return false
	return true
	
static func validate_upgrade(
	player:PlayerState,
	map:BoardState,
	research:ResearchState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext,
	cost_ctx:BuildCostContext = BuildCostContext.new()
	)->bool:
	var target_tiles = map.get_tile_at_map(coords) 
	##是否是自己的建筑
	if not target_tiles.has_owner_building(player.player_id):
		return false
	if type == Enums.BuildingType.GAIAFORMER or type == Enums.BuildingType.LOSTMINER:
		return false
	##是否有足够建筑
	if not player.is_building_available(type) :
			return false
	##判断底座建筑是否正确
	var base_building_type = player.get_faction().get_base_building(type)
	if base_building_type != target_tiles.get_building()[player.player_id]:
		return false
	##矿场判断星球
	if type == Enums.BuildingType.MINER and target_tiles.get_planet() != Enums.PlanetType.GREEN:
		return false
		
	cost_ctx.building_type = type
	var action_cost:Dictionary[Enums.ResourceType,int]
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
		Enums.PendingSourceType.TECH_TILE:
			ConfigLoader.get_tech_tile_config(ctx.subtype).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.RESEARCH_LEVEL:
			research.get_tech_on_level(ctx.subtype,ctx.value).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.FEDERATION:
			ConfigLoader.get_federation_config(ctx.subtype).get_build_enhance(cost_ctx)
	
	if cost_ctx.building_type != type:
		return false
	if cost_ctx.place_type != SpecialMinerConfig.MinerPlaceType.ANY_PLANET:
		return false
	##计算建筑花费
	var cost = calculate_upgrade_building_cost(type,player,map,coords,cost_ctx)
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		if not ResourceSystem.validate_resource_spend(player,resource,cost[resource]):
			return false
	return true
static func validate_build_gaiaformer(
	player:PlayerState,
	map:BoardState,
	research:ResearchState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext,
	cost_ctx:BuildCostContext = BuildCostContext.new()
	)->bool:
	var target_tiles = map.get_tile_at_map(coords)
	
	if target_tiles.has_building():
		return false
	##判断建筑种类
	if type != Enums.BuildingType.GAIAFORMER:
		return false
	## 判断星球
	var planet = target_tiles.get_planet()
	if planet != Enums.PlanetType.PURPLE:
		return false
	
	##判断是否有足够建筑
	if not player.is_building_available(Enums.BuildingType.GAIAFORMER):
		return false
	
	cost_ctx.building_type = type
	var action_cost:Dictionary[Enums.ResourceType,int]
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
		Enums.PendingSourceType.TECH_TILE:
			ConfigLoader.get_tech_tile_config(ctx.subtype).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.RESEARCH_LEVEL:
			research.get_tech_on_level(ctx.subtype,ctx.value).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.FEDERATION:
			ConfigLoader.get_federation_config(ctx.subtype).get_build_enhance(cost_ctx)
	
	## 计算花费
	var cost:Dictionary[Enums.ResourceType,int]
	var gaia_cost = calculate_power_gaia(player,research,cost_ctx)
	cost[Enums.ResourceType.QIC] = calculate_navi_q(player,map,research,coords,cost_ctx)
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		if not ResourceSystem.validate_resource_spend(player,resource,cost[resource]):
			return false
	if not ResourceSystem.validate_special_cost(player,Enums.SpecialCostType.GAIA_POWER,gaia_cost):
		return false
	return true
static func validate_enter_spaceship(
	player:PlayerState,
	map:BoardState,
	research:ResearchState,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext,
	cost_ctx:BuildCostContext = BuildCostContext.new()
	)->bool:
	var target_tiles = map.get_tile_at_map(coords)
	##是否格子是舰队
	if not target_tiles._tile_type == Enums.TileType.SPACESHIP:
		return false
	var type = target_tiles.get_spaceship()
	##是否有空位进舰队
	if player.spaceship.size()==3 or player.spaceship.has(type):
		return false
	
	var action_cost:Dictionary[Enums.ResourceType,int]
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
	
	##是否有资源
	var cost:Dictionary[Enums.ResourceType,int]
	cost[Enums.ResourceType.QIC] = calculate_navi_q(player,map,research,coords,cost_ctx)
	cost[Enums.ResourceType.VP] = SPACESHIP_SCORE
	##种族特殊消耗
	for ability in player.abilities:
		if not ConfigLoader.get_ability_config(ability).validate_enterspace_addition_cost(player):
			return false
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		if not ResourceSystem.validate_resource_spend(player,resource,cost[resource]):
			return false
	
	return true
static func validate_place_building(player:PlayerState,map:BoardState,coords:Vector2i)->bool:
	
	if not map.get_tile_at_map(coords).get_planet() == player.get_faction().get_home_planet():
		return false
	if map.get_building_on_map(player.player_id).size() >= player.get_faction().get_start_building_count():
		return false
	if not player.is_building_available(player.get_faction().get_start_building_type()) :
		return false
	if map.get_tile_at_map(coords).has_building():
		return false
	return true
	
#-------calculator---------
static func calculate_miner_cost(
	player:PlayerState,
	map:BoardState,
	coords:Vector2i,
	research:ResearchState,
	ctx:BuildCostContext
	)->Dictionary[Enums.ResourceType,int]:
	var cost:Dictionary[Enums.ResourceType,int] = {
		Enums.ResourceType.CREDITS:0,
		Enums.ResourceType.ORE:0,
		Enums.ResourceType.QIC:0
	}
	var destory_gaia:bool = false
	var override_occupy:bool = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_place_miner_occupy(player,map.get_tile_at_map(coords)):
			override_occupy = true
			break
	if not ctx.building_free and map.get_tiles()[coords].get_planet() == Enums.PlanetType.PINK:
		destory_gaia = true
	if not ctx.building_free and (not destory_gaia or override_occupy):
		cost[Enums.ResourceType.CREDITS] += ConfigLoader.get_building_config(Enums.BuildingType.MINER).cost[Enums.ResourceType.CREDITS]
		cost[Enums.ResourceType.ORE] += ConfigLoader.get_building_config(Enums.BuildingType.MINER).cost[Enums.ResourceType.ORE]
	
	if map.get_tiles()[coords].get_planet() == Enums.PlanetType.GREEN:
		var green_cost_override = false
		for ability in player.abilities:
			if ConfigLoader.get_ability_config(ability).override_green_cost_type():
				green_cost_override = true
				cost[ConfigLoader.get_ability_config(ability).cost_type]+= calculate_terra_ore(player,map.get_tiles()[coords],research,ctx)
		if green_cost_override:
			cost[Enums.ResourceType.QIC] += calculate_navi_q(player,map,research,coords,ctx)
		else:
			cost[Enums.ResourceType.QIC] += calculate_navi_q(player,map,research,coords,ctx)+calculate_terra_ore(player,map.get_tiles()[coords],research,ctx)
	else:
		if not destory_gaia and ctx.place_type != SpecialMinerConfig.MinerPlaceType.ON_SPACE:
			cost[Enums.ResourceType.ORE] += calculate_terra_ore(player,map.get_tiles()[coords],research,ctx)
		cost[Enums.ResourceType.QIC] += calculate_navi_q(player,map,research,coords,ctx)
	return cost
static func calculate_upgrade_building_cost(
	type:Enums.BuildingType,
	player:PlayerState,
	map:BoardState,
	coords:Vector2i,
	ctx:BuildCostContext)->Dictionary[Enums.ResourceType,int]:
	var cost:Dictionary[Enums.ResourceType,int] = {
		Enums.ResourceType.CREDITS:0,
		Enums.ResourceType.ORE:0,
		Enums.ResourceType.QIC:0
	}
	if not ctx.building_free:
		cost[Enums.ResourceType.CREDITS] += ConfigLoader.get_building_config(type).cost[Enums.ResourceType.CREDITS]
		cost[Enums.ResourceType.ORE] += ConfigLoader.get_building_config(type).cost[Enums.ResourceType.ORE]
		if type == Enums.BuildingType.TRADING_CENTER and MapSystem.has_neibour_2radius(player,map,coords):
			cost[Enums.ResourceType.CREDITS] -= TC_NEIBOUR_FREE
	return cost
static func calculate_terra_ore(
	player:PlayerState,
	tile:Tile,
	research:ResearchState,
	ctx:BuildCostContext
	)->int:
	var planet = tile.get_planet()
	var terra_level = research.get_tech_on_level(Enums.ResearchType.TERRAFORMING,player.get_research_level(Enums.ResearchType.TERRAFORMING)).get_terra_level()
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_place_miner_occupy(player,tile):
			return 0
	if planet == Enums.PlanetType.GREEN:
		return player.planet_terraforming[planet]
	else:
		return terra_level * clampi(player.planet_terraforming[planet]-ctx.terra_free,0,3)
static func calculate_terra(player:PlayerState,planet:Enums.PlanetType,)->int:
	if planet == Enums.PlanetType.GREEN:
		return 0
	else:
		return clampi(player.planet_terraforming[planet],0,3)
static func calculate_navi_q(
	player:PlayerState,
	map:BoardState,
	research:ResearchState,
	coords:Vector2i,
	ctx:BuildCostContext
	)->int:
	var distance =  MapSystem.calculate_player_distance_from_player_building(player,map,coords)
	var navi_level = research.get_tech_on_level(Enums.ResearchType.NAVIGATION,player.get_research_level(Enums.ResearchType.NAVIGATION)).get_navi_level()
	for type in player.tech_tiles:
		if player.tech_tiles[type]:
			navi_level += ConfigLoader.get_tech_tile_config(type).get_navi_level()
	var additon_distance = clampi(distance-navi_level-ctx.range_increase,0,30)
	return ceili(float(additon_distance)/2.0) 
static func calculate_power_gaia(
	player:PlayerState,
	research:ResearchState,
	ctx:BuildCostContext
	)->int:
	var gaia_cost = 0
	if not ctx.fast_gaia:
		gaia_cost = research.get_tech_on_level(Enums.ResearchType.GAIA_PROJECT,player.get_research_level(Enums.ResearchType.GAIA_PROJECT)).get_gaia_cost()
	return gaia_cost
#-------excutor-----------
static func apply_build(
	player:PlayerState,
	map:BoardState,
	game:GameState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext,
	)->bool:
	var research = game._research_state
	if not validate_build(player,map,research,type,coords,ctx):
		return false
		
	if map.get_tiles()[coords].has_owner_building(player.player_id):
		return apply_upgrade(player,map,game,type,coords,ctx)
	else:
		if type == Enums.BuildingType.MINER or type == Enums.BuildingType.LOSTMINER:
			return apply_build_miner(player,map,game,type,coords,ctx)
		elif type == Enums.BuildingType.GAIAFORMER:
			return apply_build_gaiaformer(player,map,game,type,coords,ctx)
	return false
static func apply_build_miner(
	player:PlayerState,
	map:BoardState,
	game:GameState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext,
	)->bool:
	var cost_ctx = BuildCostContext.new()
	var action_cost:Dictionary[Enums.ResourceType,int]
	var destory_gaia:bool = false
	var research = game._research_state
	var special_first = ctx.first
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
			if not game._action_state.take_action(ctx.subtype):
				player.take_action(ctx.subtype)
			game.pop_request(player.player_id)
		Enums.PendingSourceType.TECH_TILE:
			ConfigLoader.get_tech_tile_config(ctx.subtype).get_build_enhance(cost_ctx)
			game.pop_request(player.player_id)
		Enums.PendingSourceType.RESEARCH_LEVEL:
			research.get_tech_on_level(ctx.subtype,ctx.value).get_build_enhance(cost_ctx)
			game.pop_request(player.player_id)
		Enums.PendingSourceType.FEDERATION:
			ConfigLoader.get_federation_config(ctx.subtype).get_build_enhance(cost_ctx)
			game.pop_request(player.player_id)
	##如果是粉星，可以炸机
	if map.get_tiles()[coords].get_planet() == Enums.PlanetType.PINK and cost_ctx.place_type != SpecialMinerConfig.MinerPlaceType.SPECIFIC_PLANET :
		destory_gaia = true
	##花费资源
	var cost = calculate_miner_cost(player,map,coords,research,cost_ctx)
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		ResourceSystem.apply_spend_resource(player,resource,cost[resource],special_first)
	
	
	var type_count:int = MapSystem.calculate_player_type_count(player,map).size()
	var sector_count:int = MapSystem.calculate_player_sector_count(player,map).size()
	var deepspace_count:int = MapSystem.calculate_player_deepspace_count(player,map).size()
	
	var override_occupy:bool = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_place_miner_occupy(player,map.get_tile_at_map(coords)):
			override_occupy = true
			break
	if destory_gaia and not override_occupy:
		player._destroy_gaia()
	##在太空建黑星和失落矿场
	if cost_ctx.place_type == SpecialMinerConfig.MinerPlaceType.ON_SPACE:
		map.get_tiles()[coords].set_planet(Enums.PlanetType.BLACK)
		map.get_tiles()[coords].set_building(type,player.player_id)
		research.build_lost_miner()
	else:
		map.get_tiles()[coords].set_building(type,player.player_id)
		player.place_building(type)
	##如果挨着联邦，则划入联邦
	MapSystem.apply_add_building(player,map,coords) 
	##触发吸魔
	apply_activate_passive_charge_power(player,game,coords)
	
	##触发得分
	if map.get_tiles()[coords].get_planet() == Enums.PlanetType.CYAN and not override_occupy:
		ScoreSystem.apply_change_vp(player,CYAN_SCORE,Enums.ScoringType.CYAN_COLONIZED)
	var trigger_array:Array[ScoreEffectConfig.ConditionType]
	trigger_array.append(ScoreEffectConfig.ConditionType.MINER)
	if map.get_tiles()[coords].get_planet() == Enums.PlanetType.GREEN and not override_occupy:
		trigger_array.append(ScoreEffectConfig.ConditionType.GREEN)
	if map.get_tiles()[coords].get_planet() == Enums.PlanetType.PINK and not override_occupy:
		trigger_array.append(ScoreEffectConfig.ConditionType.PINK)
	if MapSystem.calculate_player_type_count(player,map).size()>type_count:
		trigger_array.append(ScoreEffectConfig.ConditionType.NEW_TYPE)
	if MapSystem.calculate_player_sector_count(player,map).size()>sector_count or MapSystem.calculate_player_deepspace_count(player,map).size()>deepspace_count:
			trigger_array.append(ScoreEffectConfig.ConditionType.NEW_SECTOR_AND_DEEPSPACE)
	if not override_occupy:
		for n in calculate_terra(player,map.get_tiles()[coords].get_planet()):
			trigger_array.append(ScoreEffectConfig.ConditionType.TERRA)
	if map.get_tile_at_map(coords).get_building().size() == 2:
		trigger_array.append(ScoreEffectConfig.ConditionType.MINER_OCCUPY)
	for trigger in trigger_array:
		ScoreSystem.apply_trigger_score(player,game._round_state,trigger)
		for ability in player.abilities:
			ConfigLoader.get_ability_config(ability).apply_trigger_award(player,trigger)
	return true
static func apply_build_gaiaformer(
	player:PlayerState,
	map:BoardState,
	game:GameState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext
	)->bool:
	var cost_ctx = BuildCostContext.new()
	var action_cost:Dictionary[Enums.ResourceType,int]
	var research = game._research_state
	var special_first = ctx.first
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
			if not game._action_state.take_action(ctx.subtype):
				player.take_action(ctx.subtype)
			game.pop_request(player.player_id)
	
	## 花费
	var gaia_cost = calculate_power_gaia(player,research,cost_ctx)
	var cost:Dictionary[Enums.ResourceType,int]
	cost[Enums.ResourceType.QIC] = calculate_navi_q(player,map,research,coords,cost_ctx)
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		ResourceSystem.apply_spend_resource(player,resource,cost[resource],special_first)
	ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.GAIA_POWER,gaia_cost)
	## 建造建筑
	map.get_tiles()[coords].set_building(type,player.player_id)
	player.place_building(type)
	if cost_ctx.fast_gaia:
		map.get_tiles()[coords].set_planet(Enums.PlanetType.GREEN)
	return true
static func apply_upgrade(
	player:PlayerState,
	map:BoardState,
	game:GameState,
	type:Enums.BuildingType,
	coords:Vector2i,
	ctx:BaseCommand.SourceContext
	)->bool:
	var cost_ctx = BuildCostContext.new()
	var action_cost:Dictionary[Enums.ResourceType,int]
	var special_first = ctx.first
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
			if not game._action_state.take_action(ctx.subtype):
				player.take_action(ctx.subtype)
			game.pop_request(player.player_id)
		Enums.PendingSourceType.TECH_TILE:
			ConfigLoader.get_tech_tile_config(ctx.subtype).get_build_enhance(cost_ctx)
			game.pop_request(player.player_id)
		Enums.PendingSourceType.FEDERATION:
			ConfigLoader.get_federation_config(ctx.subtype).get_build_enhance(cost_ctx)
			game.pop_request(player.player_id)
	##建筑花费
	var cost = calculate_upgrade_building_cost(type,player,map,coords,cost_ctx)
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		ResourceSystem.apply_spend_resource(player,resource,cost[resource],special_first)
	##计数
	var type_count:int = MapSystem.calculate_player_type_count(player,map).size()
	var sector_count:int = MapSystem.calculate_player_sector_count(player,map).size()
	var deepspace_count:int = MapSystem.calculate_player_deepspace_count(player,map).size()
	##建造建筑
	map.get_tiles()[coords].set_building(type,player.player_id)
	player.place_building(type)
	player.withdraw_building(player.get_faction().get_base_building(type))
	##建造后奖励
	var source_ctx =  PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.BUILDING,type)
	if type == Enums.BuildingType.RESEARCH_LAB or type == Enums.BuildingType.ACADEMIES_LEFT or type == Enums.BuildingType.ACADEMIES_RIGHT:
		var effect = SpecialAwardConfig.new()
		effect.special_award = Enums.SpecialGainType.GAIN_TECH_TILE
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
		if ActionGenerator.get_all_valid_actions(game,player.player_id).size() == 0:
			game.pop_request(player.player_id)
	if type == Enums.BuildingType.PLANETARY_INSTITUE:
		for effect in player.get_faction().planetary_institue.effect_config:
			EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	if type == Enums.BuildingType.ACADEMIES_RIGHT:
		var effect = ActionGainConfig.new()
		effect.action_gain = player.get_faction().building_board.academies_aciton
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	##触发吸魔
	apply_activate_passive_charge_power(player,game,coords)
	##如果挨着联邦，则划入联邦
	if type == Enums.BuildingType.MINER:
		MapSystem.apply_add_building(player,map,coords) 
	##触发种族能力钩子
	for ability in player.abilities:
		ConfigLoader.get_ability_config(ability).apply_building_ability_unlock(player,game,type)
	##触发得分
	var trigger_array:Array[ScoreEffectConfig.ConditionType]
	if type == Enums.BuildingType.MINER:
		trigger_array.append(ScoreEffectConfig.ConditionType.MINER)
		trigger_array.append(ScoreEffectConfig.ConditionType.GREEN)
		if MapSystem.calculate_player_type_count(player,map).size()>type_count:
			trigger_array.append(ScoreEffectConfig.ConditionType.NEW_TYPE)
		if MapSystem.calculate_player_sector_count(player,map).size()>sector_count or MapSystem.calculate_player_deepspace_count(player,map).size()>deepspace_count:
			trigger_array.append(ScoreEffectConfig.ConditionType.NEW_SECTOR_AND_DEEPSPACE)
	elif type == Enums.BuildingType.TRADING_CENTER:
		trigger_array.append(ScoreEffectConfig.ConditionType.TRADING_CENTER)
	elif type == Enums.BuildingType.RESEARCH_LAB:
		trigger_array.append(ScoreEffectConfig.ConditionType.RESEARCH_LAB)
	elif type == Enums.BuildingType.PLANETARY_INSTITUE or type == Enums.BuildingType.ACADEMIES_LEFT or type == Enums.BuildingType.ACADEMIES_RIGHT:
		trigger_array.append(ScoreEffectConfig.ConditionType.BIG_BUILDING)
	
	for trigger in trigger_array:
		ScoreSystem.apply_trigger_score(player,game._round_state,trigger)
		for ability in player.abilities:
			ConfigLoader.get_ability_config(ability).apply_trigger_award(player,trigger)
	return true
static func apply_enter_spaceship(player:PlayerState,map:BoardState,game:GameState,coords:Vector2i,ctx:BaseCommand.SourceContext)->bool:
	var cost_ctx = BuildCostContext.new()
	var action_cost:Dictionary[Enums.ResourceType,int]
	var research = game._research_state
	var action = game._action_state
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_build_enhance(cost_ctx)
			action_cost = ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
			if not game._action_state.take_action(ctx.subtype):
				player.take_action(ctx.subtype)
			game.pop_request(player.player_id)
	##花费资源
	var type = map.get_tile_at_map(coords).get_spaceship()
	var cost:Dictionary[Enums.ResourceType,int]
	cost[Enums.ResourceType.QIC] = calculate_navi_q(player,map,research,coords,cost_ctx)
	cost[Enums.ResourceType.VP] = SPACESHIP_SCORE
	##种族特殊消耗
	for ability in player.abilities:
		ConfigLoader.get_ability_config(ability).execute_enterspace_addtion_cost(player)
			
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		if resource == Enums.ResourceType.VP:
			ScoreSystem.apply_change_vp(player,-cost[resource],Enums.ScoringType.ENTER_SPACESHIP)
		else:
			ResourceSystem.apply_spend_resource(player,resource,cost[resource])
	
	player.enter_spaceship(type)
	var award = action.enter_spaceship(type,player.player_id)
	for resource in award:
		ResourceSystem.apply_gain_resource(player,resource,award[resource],Enums.ScoringType.ENTER_SPACESHIP)
	return true
static func apply_place_building(player:PlayerState,game:GameState,coords:Vector2i)->bool:
	var map = game._board_state
	if not validate_place_building(player,map,coords):
		return false
	var building_type = player.get_faction().get_start_building_type()
	player.place_building(building_type)
	map.get_tile_at_map(coords).set_building(building_type,player.player_id)
	##要塞奖励
	var source_ctx =  PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.BUILDING,building_type)
	if building_type == Enums.BuildingType.PLANETARY_INSTITUE:
		for effect in player.get_faction().planetary_institue.effect_config:
			EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	return true
	
static func apply_activate_passive_charge_power(player:PlayerState,game:GameState,coords:Vector2i):
	var map = game._board_state
	var buildings = map.get_2radius_buildings_pos(coords)
	var power_charge:Dictionary[int,int]#key = player_charged value  = charge num
	##计算建筑提供充能
	for building_coord in buildings:
		var tile = map.get_tile_at_map(building_coord)
		for player_id in tile.get_building():
			if player_id == player.player_id or tile.get_building()[player_id] == Enums.BuildingType.GAIAFORMER:
				continue
			if power_charge.has(player_id):
				power_charge[player_id] = maxi(power_charge[player_id],FederationSystem.calculate_building_power(game.get_player(player_id),tile.get_building()[player_id],tile))
			else:
				power_charge[player_id] = FederationSystem.calculate_building_power(game.get_player(player_id),tile.get_building()[player_id],tile)
	##计算玩家可以充能的数量 计算玩家可以花费的VP
	for player_id in power_charge.keys():
		##终局之后不吸魔
		if game._round_state.current_round == 6 and game._round_state.pass_order.has(player_id):
			power_charge.erase(player_id)
			continue
		var override_passive_charge:bool = false
		for ability in game.get_player(player_id).abilities:
			if ConfigLoader.get_ability_config(ability).override_passive_charge():
				override_passive_charge = true
			ConfigLoader.get_ability_config(ability).apply_passive_charge_addition_gain(game.get_player(player_id),game,power_charge[player_id])
		if override_passive_charge:
			power_charge.erase(player_id)
			continue
		power_charge[player_id] = mini(power_charge[player_id],ResourceSystem.calculate_power_charge_capacity(game.get_player(player_id)))
		power_charge[player_id] = mini(power_charge[player_id],game.get_player(player_id).get_resource_count(Enums.ResourceType.VP)+1)
		
	##给gamestate被动充能请求
	var source_ctx =  PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.BUILDING,-1)
	for player_id in power_charge:
		##如果存在吸魔任务，则从前插入任务
		if game.get_player_pending_requests(player_id).size()>0 and power_charge[player_id]>0:
			game.push_front_request(player_id,PendingRequestFactory.create_passive_charge_pending_request(source_ctx,power_charge[player_id]))
			continue
		if power_charge[player_id]>1 :
			game.push_request(player_id,PendingRequestFactory.create_passive_charge_pending_request(source_ctx,power_charge[player_id]))
		elif power_charge[player_id]==1:
			##伊塔需要选择是否充能
			if game.get_player(player_id).get_faction().faction_type == Enums.FactionType.ITARS: # or game.get_player(player_id).abilities.has(45):
				game.push_request(player_id,PendingRequestFactory.create_passive_charge_pending_request(source_ctx,power_charge[player_id]))
			else :
				ResourceSystem.apply_gain_resource(game.get_player(player_id),Enums.IncomeType.CHARGE_POWER,power_charge[player_id],Enums.ScoringType.PASSIVE_POWER_CHARGE)
class BuildCostContext:
	var terra_free:int = 0
	var range_increase:int = 0
	var building_free:bool = false
	var specific_planet:Enums.PlanetType
	var fast_gaia:bool = false
	var building_type:Enums.BuildingType = Enums.BuildingType.MINER
	var place_type:SpecialMinerConfig.MinerPlaceType = SpecialMinerConfig.MinerPlaceType.ANY_PLANET

	func reset():
		terra_free = 0
		range_increase = 0
		building_free = false
		specific_planet = Enums.PlanetType.BLUE
		fast_gaia = false
		building_type = Enums.BuildingType.MINER
		place_type = SpecialMinerConfig.MinerPlaceType.ANY_PLANET
