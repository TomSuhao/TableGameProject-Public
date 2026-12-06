class_name SpecialActionSystem

#==========核心函数============
#----------validator---------
static func validate_special_action(player:PlayerState,game:GameState,request:Dictionary,params:Dictionary)->bool:
	var request_type = request["request_type"]
	match request_type:
		PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
			match request["special_action_type"]:
				Enums.SpecialActionType.PLACE_STATION:
					return validate_place_station(player,game,params)
				Enums.SpecialActionType.SWAP_PLANETARY_INSTITUE:
					return validate_swap_planetary_institue(player,game,params)
				Enums.SpecialActionType.DOWNGRADE:
					return validate_downgrade_research_lab(player,game,params)
				Enums.SpecialActionType.ADVANCE_LOWEST_LEVEL:
					return validate_advance_lowest_level(player,game,params)
				Enums.SpecialActionType.PLACE_POWER_RING:
					return validate_place_power_ring(player,game,params)
				Enums.SpecialActionType.PINK_GAIA:
					return validate_pink_gaia(player,game,params)
		PendingRequestFactory.PendingRequestType.FACTION_ABILITY:
			match request["ability_id"]:
				45:##利爪要塞吸魔
					return validate_special_passive_charge(player,game,params)
				47:##伊塔爆豆拿板
					return validate_gaia_gain_tech_tile(player,game,params)
				48:##人类盖亚拿资源
					return validate_gaia_gain_resource(player,game,params)
				49:##智械选行动
					return validate_choose_action(player,game,params)
				20:##利爪脑石使用选择
					return validate_special_power_spend(player,game,params)
	
	return false
##验证蜂人放置空间站行动
static func validate_place_station(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params.get("coords")
	if coords == null:
		return false
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	
	
	if not player.actions.has(Enums.ActionType.PLACE_STATION):
		return false
	if not player.actions[Enums.ActionType.PLACE_STATION]:
		return false
	if not tile:
		return false
	if tile._tile_type != Enums.TileType.SPACE:
		return false
	
	if tile.has_owern_satellite(player.player_id):
		return false
	
	##验证资源
	var q_cost = BuildSystem.calculate_navi_q(player,map,game._research_state,coords,BuildSystem.BuildCostContext.new())
	if not ResourceSystem.validate_resource_spend(player,Enums.ResourceType.QIC,q_cost):
		return false
	return true
##验证大使交换要塞行动
static func validate_swap_planetary_institue(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params.get("coords")
	if coords == null:
		return false
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	if not player.actions.has(Enums.ActionType.SWAP_PLANETARY_INSTITUE):
		return false
	if not player.actions[Enums.ActionType.SWAP_PLANETARY_INSTITUE]:
		return false
	if not tile:
		return false
	if tile._tile_type != Enums.TileType.PLANET:
		return false
	if not tile.has_owner_building(player.player_id):
		return false
	if tile.get_building()[player.player_id] != Enums.BuildingType.MINER:
		return false
	if player.is_building_available(Enums.BuildingType.PLANETARY_INSTITUE):
		return false
	return true
	
##验证章鱼降级行动
static func validate_downgrade_research_lab(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params.get("coords")
	if coords == null:
		return false
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	if not player.actions.has(Enums.ActionType.DOWNGRADE):
		return false
	if not player.actions[Enums.ActionType.DOWNGRADE]:
		return false
	if not tile:
		return false
	if tile._tile_type != Enums.TileType.PLANET:
		return false
	if not tile.has_owner_building(player.player_id):
		return false
	if tile.get_building()[player.player_id] != Enums.BuildingType.RESEARCH_LAB:
		return false
	if not player.is_building_available(Enums.BuildingType.TRADING_CENTER):
		return false
	return true
##验证机器人升级行动
static func validate_advance_lowest_level(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var type = params.get("type")
	if type == null:
		return false
	if not player.actions.has(Enums.ActionType.ADVANCE_LOWEST_LEVEL):
		return false
	if not player.actions[Enums.ActionType.ADVANCE_LOWEST_LEVEL]:
		return false
	for value in Enums.ResearchType.values():
		if player.get_research_level(value) <  player.get_research_level(type):
			return false
	return true
##验证主角套圈行动
static func validate_place_power_ring(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params.get("coords")
	if coords == null:
		return false
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	if not player.actions.has(Enums.ActionType.PLACE_POWER_RING):
		return false
	if not player.actions[Enums.ActionType.PLACE_POWER_RING]:
		return false
	if not tile:
		return false
	if tile._tile_type != Enums.TileType.PLANET:
		return false
	if not tile.has_owner_building(player.player_id):
		return false
	if tile.get_building()[player.player_id] == Enums.BuildingType.GAIAFORMER:
		return false
	if tile._special_token.has(player.player_id):
		return false
	
	return true
##验证人类特殊炸机
static func validate_pink_gaia(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params.get("coords")
	if coords == null:
		return false
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	if not player.actions.has(Enums.ActionType.PINK_GAIA):
		return false
	if not player.actions[Enums.ActionType.PINK_GAIA]:
		return false
	if not tile:
		return false
	if tile._tile_type != Enums.TileType.PLANET:
		return false
	if tile.has_building():
		return false
	if tile._planet_type != Enums.PlanetType.PINK:
		return false
	if not player._is_gaia_available():
		return false
	if not player.is_building_available(Enums.BuildingType.MINER):
		return false
	var gaia_cost = BuildSystem.calculate_power_gaia(player,game._research_state,BuildSystem.BuildCostContext.new())
	if not ResourceSystem.validate_special_cost(player,Enums.SpecialCostType.GAIA_POWER,gaia_cost):
		return false
	if not ResourceSystem.validate_resource_spend(player,Enums.ResourceType.CREDITS,3):
		return false
	return true
##伊塔爆豆拿板
static func validate_gaia_gain_tech_tile(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var num = params.get("value")
	if num == null:
		return false
	if not player.abilities.has(47):
		return false
	if not ResourceSystem.validate_special_cost(player,Enums.SpecialCostType.DISCARD_POWER_GAIA,num*ConfigLoader.get_ability_config(47).power_cost_per_tile):
		return false
	return true
##人类盖亚回资源
static func validate_gaia_gain_resource(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var exchange = params.get("value")
	if exchange == null:
		return false
	var power = Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER_GAIA))
	var total_power_cost:int = 0
	
	if not player.abilities.has(48):
		return false
	
	for resource in exchange:
		if not ConfigLoader.get_ability_config(48).power_cost.has(resource):
			return false
		total_power_cost += ConfigLoader.get_ability_config(48).power_cost[resource]*exchange[resource]
	if total_power_cost != power:
		return false
	return true
##智械选择行动
static func validate_choose_action(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var type = params.get("value")
	if type == null:
		return false
	if not player.abilities.has(49):
		return false
	if not player.faction_state[type]:
		return false
	var action_point = ConfigLoader.get_ability_config(49).actions.find(type)
	if action_point == -1:
		return false
	if game._round_state.current_round<=3 and action_point>=3:
		return false
	if game._round_state.current_round>3 and action_point <3:
		return false
	
	return true
static func validate_special_passive_charge(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var accept = params.get("accept")
	var charge_first = params.get("value")
	if accept == null or charge_first == null:
		return false
	if not player.abilities.has(45):
		return false
	var pending_request = game.peek_request(player.player_id)
	var charge_first_power = pending_request["param"]["num"][0]
	var gain_first_power = pending_request["param"]["num"][1]
	charge_first_power = mini(charge_first_power,ResourceSystem.calculate_power_charge_capacity(player))
	charge_first_power = mini(charge_first_power,player.get_resource_count(Enums.ResourceType.VP)+1)
	gain_first_power = mini(gain_first_power,ResourceSystem.calculate_power_charge_capacity(player)+2)
	gain_first_power = mini(gain_first_power,player.get_resource_count(Enums.ResourceType.VP)+1)
	if accept:
		if charge_first:
			if charge_first_power == 0:
				return false
	return true
static func validate_special_power_spend(player:PlayerState,game:GameState,params:Dictionary)->bool:
	if player.powers[Enums.PowerArea.POWER3][PlayerState.PowerType.SPECIAL] < 1:
		return false
	return true
#----------calculator---------

#---------executor-----------
static func apply_special_action(player:PlayerState,game:GameState,request:Dictionary,params:Dictionary)->bool:
	if not validate_special_action(player,game,request,params):
		return false
	
	var request_type = request["request_type"]
	match request_type:
		PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
			match request["special_action_type"]:
				Enums.SpecialActionType.PLACE_STATION:
					return apply_place_station(player,game,params)
				Enums.SpecialActionType.SWAP_PLANETARY_INSTITUE:
					return apply_swap_planetary_institue(player,game,params)
				Enums.SpecialActionType.DOWNGRADE:
					return apply_downgrade_research_lab(player,game,params)
				Enums.SpecialActionType.ADVANCE_LOWEST_LEVEL:
					return apply_advance_lowest_level(player,game,params)
				Enums.SpecialActionType.PLACE_POWER_RING:
					return apply_place_power_ring(player,game,params)
				Enums.SpecialActionType.PINK_GAIA:
					return apply_pink_gaia(player,game,params)
		PendingRequestFactory.PendingRequestType.FACTION_ABILITY:
			match request["ability_id"]:
				45:##利爪要塞吸魔
					return apply_special_passive_charge(player,game,params)
				47:##伊塔爆豆拿板
					return apply_gaia_gain_tech_tile(player,game,params)
				48:##人类盖亚拿资源
					return apply_gaia_gain_resource(player,game,params)
				49:##智械选行动
					return apply_choose_action(player,game,params)
				20:##利爪脑石使用选择
					return apply_special_power_spend(player,game,params)
	return false
##执行蜂人放置空间站行动
static func apply_place_station(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params["coords"]
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	
	var q_cost = BuildSystem.calculate_navi_q(player,map,game._research_state,coords,BuildSystem.BuildCostContext.new())
	ResourceSystem.apply_spend_resource(player,Enums.ResourceType.QIC,q_cost)
	
	tile.set_satellite(player.player_id,Tile.SatelliteType.SPECIAL)
	MapSystem.apply_add_building(player,map,coords)
	
	player.take_action(Enums.ActionType.PLACE_STATION)
	
	game.pop_request(player.player_id)
	return true
##执行大使交换要塞行动
static func apply_swap_planetary_institue(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params["coords"]
	var map = game._board_state
	var m_tile = map.get_tile_at_map(coords)
	var buildings = map.get_building_on_map(player.player_id)
	var planetary_institue_pos:Vector2i
	for pos in buildings:
		if buildings[pos] == Enums.BuildingType.PLANETARY_INSTITUE:
			planetary_institue_pos = pos
			continue
	m_tile.set_building(Enums.BuildingType.PLANETARY_INSTITUE,player.player_id)
	map.get_tile_at_map(planetary_institue_pos).set_building(Enums.BuildingType.MINER,player.player_id)
	player.take_action(Enums.ActionType.SWAP_PLANETARY_INSTITUE)
	game.pop_request(player.player_id)
	return true
##执行章鱼降级行动
static func apply_downgrade_research_lab(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params["coords"]
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	
	tile.set_building(Enums.BuildingType.TRADING_CENTER,player.player_id)
	player.place_building(Enums.BuildingType.TRADING_CENTER)
	player.withdraw_building(Enums.BuildingType.RESEARCH_LAB)
	
	game.pop_request(player.player_id)
	
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.TECH_TILE,
		-1,
		)
	var effect = ActionEnhanceConfig.new()
	effect.action_enhance[ActionEnhanceConfig.ActionEnhanceType.ADVANCE] = 0
	EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	if ActionGenerator.get_all_valid_actions(game,player.player_id).size() == 0:
		game.pop_request(player.player_id)
	player.take_action(Enums.ActionType.DOWNGRADE)
	
	
	BuildSystem.apply_activate_passive_charge_power(player,game,coords)
	
	ScoreSystem.apply_trigger_score(player,game._round_state,ScoreEffectConfig.ConditionType.TRADING_CENTER)
	return true
##执行机器人升级行动
static func apply_advance_lowest_level(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var type = params["type"]
	var source_ctx = BaseCommand.SourceContext.new()
	source_ctx.source_type = Enums.PendingSourceType.FACTION
	if not ResearchSystem.apply_advance_level(player,game,type,source_ctx):
		return false
	game.pop_request(player.player_id)
	player.take_action(Enums.ActionType.ADVANCE_LOWEST_LEVEL)
	return true
##执行主角套圈行动
static func apply_place_power_ring(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params["coords"]
	var map = game._board_state
	var tile = map.get_tile_at_map(coords)
	
	tile.set_special_token(Tile.SpecialTokenType.POWER_RING,player.player_id)
	player.take_action(Enums.ActionType.PLACE_POWER_RING)
	game.pop_request(player.player_id)
	return true
static func apply_pink_gaia(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var coords = params["coords"]
	var map = game._board_state
	var research = game._research_state
	var tile = map.get_tile_at_map(coords)
	var cost_ctx = BuildSystem.BuildCostContext.new()
	##花费资源
	var gaia_cost = BuildSystem.calculate_power_gaia(player,research,cost_ctx)
	var cost:Dictionary[Enums.ResourceType,int]
	cost[Enums.ResourceType.QIC] = BuildSystem.calculate_navi_q(player,map,research,coords,cost_ctx)
	cost[Enums.ResourceType.CREDITS] = 3
	for resource in cost:
		ResourceSystem.apply_spend_resource(player,resource,cost[resource])
	ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.GAIA_POWER,gaia_cost)
	ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.GAIA_GAIA,1)
	
	var type_count:int = MapSystem.calculate_player_type_count(player,map).size()
	var sector_count:int = MapSystem.calculate_player_sector_count(player,map).size()
	var deepspace_count:int = MapSystem.calculate_player_deepspace_count(player,map).size()
	
	
	tile.set_building(Enums.BuildingType.MINER,player.player_id)
	player.place_building(Enums.BuildingType.MINER)
	##如果挨着联邦，则划入联邦
	MapSystem.apply_add_building(player,map,coords) 
	##触发吸魔
	BuildSystem.apply_activate_passive_charge_power(player,game,coords)
	
	player.take_action(Enums.ActionType.PINK_GAIA)
	#player.remove_action(Enums.ActionType.PINK_GAIA)
	game.pop_request(player.player_id)
	
	##触发得分
	var trigger_array:Array[ScoreEffectConfig.ConditionType]
	trigger_array.append(ScoreEffectConfig.ConditionType.MINER)
	if map.get_tiles()[coords].get_planet() == Enums.PlanetType.PINK:
		trigger_array.append(ScoreEffectConfig.ConditionType.PINK)
	if MapSystem.calculate_player_type_count(player,map).size()>type_count:
		trigger_array.append(ScoreEffectConfig.ConditionType.NEW_TYPE)
	if MapSystem.calculate_player_sector_count(player,map).size()>sector_count or MapSystem.calculate_player_deepspace_count(player,map).size()>deepspace_count:
			trigger_array.append(ScoreEffectConfig.ConditionType.NEW_SECTOR_AND_DEEPSPACE)
	if map.get_tile_at_map(coords).get_building().size() == 2:
		trigger_array.append(ScoreEffectConfig.ConditionType.MINER_OCCUPY)
	for trigger in trigger_array:
		ScoreSystem.apply_trigger_score(player,game._round_state,trigger)
		for ability in player.abilities:
			ConfigLoader.get_ability_config(ability).apply_trigger_award(player,trigger)
	return true
##伊塔爆豆拿板
static func apply_gaia_gain_tech_tile(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var num:int = params["value"]
	var power_per_tile = ConfigLoader.get_ability_config(47).power_cost_per_tile
	
	game.pop_request(player.player_id)
	game._round_state.is_use_main_action = true
	var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.FACTION,-1)
	for i in num:
		ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.DISCARD_POWER_GAIA,power_per_tile)
		var effect = SpecialAwardConfig.new()
		effect.special_award = Enums.SpecialGainType.GAIN_TECH_TILE
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	return true
##人类盖亚回资源
static func apply_gaia_gain_resource(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var exchange = params["value"]
	
	for resource in exchange:
		ResourceSystem.apply_gain_resource(player,resource,exchange[resource],Enums.ScoringType.FACTION_ABILITY)
	
	game.pop_request(player.player_id)
	
	game._round_state.is_phase_triggered = true
	return true
##智械选择行动
static func apply_choose_action(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var type = params["value"]
	for action in player.actions.keys():
		if player.faction_state.has(action):
			player.remove_action(action)
	player.gain_action(type)
	player.faction_state[type] = false
	
	game.pop_request(player.player_id)
	return true

static func apply_special_passive_charge(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var accept = params.get("accept")
	var charge_first = params.get("value")
	var cost:int
	var pending_request = game.peek_request(player.player_id)
	var charge_first_power = pending_request["param"]["num"][0]
	var gain_first_power = pending_request["param"]["num"][1]
	charge_first_power = mini(charge_first_power,ResourceSystem.calculate_power_charge_capacity(player))
	charge_first_power = mini(charge_first_power,player.get_resource_count(Enums.ResourceType.VP)+1)
	gain_first_power = mini(gain_first_power,ResourceSystem.calculate_power_charge_capacity(player)+2)
	gain_first_power = mini(gain_first_power,player.get_resource_count(Enums.ResourceType.VP)+1)
	if accept:
		if charge_first:
			cost = charge_first_power-1
			ResourceSystem.apply_gain_resource(player,Enums.IncomeType.CHARGE_POWER,cost+1,Enums.ScoringType.PASSIVE_POWER_CHARGE)
			ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER1,1,Enums.ScoringType.PASSIVE_POWER_CHARGE)
			ScoreSystem.apply_change_vp(player,-cost,Enums.ScoringType.PASSIVE_POWER_CHARGE)
		else:
			cost = gain_first_power-1
			ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER1,1,Enums.ScoringType.PASSIVE_POWER_CHARGE)
			ResourceSystem.apply_gain_resource(player,Enums.IncomeType.CHARGE_POWER,cost+1,Enums.ScoringType.PASSIVE_POWER_CHARGE)
			ScoreSystem.apply_change_vp(player,-cost,Enums.ScoringType.PASSIVE_POWER_CHARGE)
	game.pop_request(player.player_id)
	return true
static func apply_special_power_spend(player:PlayerState,game:GameState,params:Dictionary)->bool:
	var source_type = params.get("type")
	var special_first = params.get("value")
	var id = params.get("id")
	var times = params.get("times")
	game.pop_request(player.player_id)
	match source_type:
		BaseCommand.CommandType.ACTION:
			return ActionSystem.apply_action(player,game,id,special_first)
		BaseCommand.CommandType.EXCHANGE:
			return ResourceSystem.apply_exchange(player,id,times,special_first)
	return true
