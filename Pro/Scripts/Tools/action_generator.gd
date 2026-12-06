##给出玩家所有能做的行动
class_name ActionGenerator

## 魔力收入评分模式：优先把本次收入结算后的 3 区可用魔力做到最大。
## 核心调用：_calculate_power_income_candidate_orders() 生成 AI 可选 PowerIncomeCommand 顺序时使用。
const POWER_INCOME_SCORE_IMMEDIATE:int = 0

## 魔力收入评分模式：优先减少本次充能点数浪费，保留更顺滑的后续魔力循环。
## 核心调用：_calculate_power_income_candidate_orders() 生成“少浪费”候选顺序时使用。
const POWER_INCOME_SCORE_EFFICIENT:int = 1

## 魔力收入评分模式：在 3 区豆、2 区豆、1 区豆和浪费充能之间取折中。
## 核心调用：_calculate_power_income_candidate_orders() 给 MCTS 提供第三种策略候选时使用。
const POWER_INCOME_SCORE_BALANCED:int = 2

## 魔力模拟状态下标：1 区普通魔力豆数量。
## 核心调用：_create_power_income_state()、_simulate_power_income_state()、_score_power_income_state()。
const POWER_STATE_P1_NORMAL:int = 0

## 魔力模拟状态下标：1 区特殊魔力豆数量，例如脑石。
## 核心调用：_create_power_income_state()、_simulate_power_income_state()、_score_power_income_state()。
const POWER_STATE_P1_SPECIAL:int = 1

## 魔力模拟状态下标：2 区普通魔力豆数量。
## 核心调用：_create_power_income_state()、_simulate_power_income_state()、_score_power_income_state()。
const POWER_STATE_P2_NORMAL:int = 2

## 魔力模拟状态下标：2 区特殊魔力豆数量，例如脑石。
## 核心调用：_create_power_income_state()、_simulate_power_income_state()、_score_power_income_state()。
const POWER_STATE_P2_SPECIAL:int = 3

## 魔力模拟状态下标：3 区普通魔力豆数量。
## 核心调用：_create_power_income_state()、_simulate_power_income_state()、_score_power_income_state()。
const POWER_STATE_P3_NORMAL:int = 4

## 魔力模拟状态下标：3 区特殊魔力豆数量，例如脑石。
## 核心调用：_create_power_income_state()、_simulate_power_income_state()、_score_power_income_state()。
const POWER_STATE_P3_SPECIAL:int = 5

## 魔力模拟状态下标：本次收入顺序中被浪费掉的充能点数。
## 核心调用：_charge_power_income_state() 记录溢出充能，_score_power_income_state() 做候选取舍。
const POWER_STATE_WASTED_CHARGE:int = 6

static func get_all_valid_actions(game:GameState,player_id:int)->Array[BaseCommand]:
	
	var map = game._board_state
	var game_round = game._round_state
	var actions  = game._action_state
	var research = game._research_state
	var player = game.get_player(player_id)
	var valid_command:Array[BaseCommand]
	if game.peek_request(player_id).is_empty() and game.get_current_player_id() == player_id and not game_round.is_phase_triggered:
		var start_time = Time.get_ticks_msec()
		var action_ctx = BaseCommand.SourceContext.new()
		match game.current_game_phase:
			GameState.GamePhaseType.ROTATE_SECTOR:
				var cmd = ConfirmMapCommand.new(player_id)
				if cmd.validate(game):
					valid_command.append(cmd)
				else:
					cmd = RotateCommand.new(player_id)
					##需要辅助算法计算如何旋转
					var neibor = MapSystem.calculate_neibour_planet(game._board_state)
					cmd.coords = neibor[0]
					valid_command.append(cmd)
			GameState.GamePhaseType.CHOOSE_FACTION:
				for value in Enums.FactionType.values():
					if value == Enums.FactionType.NONE:
						continue
					var cmd = FactionCommand.new(player_id)
					cmd.faction_type = value
					if cmd.validate(game):
						valid_command.append(cmd)
			GameState.GamePhaseType.PLACE_BUILDING:
				var home_planet = player.get_faction().get_home_planet()
				for coords in map.get_tiles():
					if map.get_tile_at_map(coords).get_planet() == home_planet:
						var cmd = PlaceBuildingCommand.new(player_id)
						cmd.coords = coords
						if cmd.validate(game):
							valid_command.append(cmd)
			GameState.GamePhaseType.CHOOSE_BOOSTER:
				for type in game_round.boosters:
					var cmd = BoosterCommand.new(player_id)
					cmd.booster_type = type
					if cmd.validate(game):
						valid_command.append(cmd)
			GameState.GamePhaseType.GAME_ROUND:
				##判断快速行动
				for exchange in player.exchanges:
					var cmd = ExchangeCommand.new(player_id)
					cmd.exchange_id = exchange
					cmd.times = 1
					if cmd.validate(game):
						valid_command.append(cmd)
				if game_round.is_use_main_action:
					valid_command.append(EndTurnCommand.new(player_id))
					return valid_command
				##判断建造
				#var start_time2 = Time.get_ticks_msec()
				var cost_ctx = BuildSystem.BuildCostContext.new()
				for type in Enums.BuildingType.values():
					for coords in get_build_range(game,player,type,action_ctx,cost_ctx):
						if BuildSystem.validate_build(player,map,research,type,coords,action_ctx,cost_ctx):
							var cmd = BuildCommand.new(player_id)
							cmd.map_coords = coords
							cmd.building_type = type
							if cmd.validate(game):
								valid_command.append(cmd)
				#var end_time2 = Time.get_ticks_msec()
				#print("基础建造行动判断: ",end_time2-start_time2)
				##判断升级科技
				for type in Enums.ResearchType.values():
					var cmd = AdvanceCommand.new(player_id)
					cmd.research_type = type
					if cmd.validate(game):
						valid_command.append(cmd)
				##判断键入舰队
				for type in Enums.SpaceshipType.values():
					var cmd = EnterSpaceshipCommand.new(player_id)
					cmd.coords = map.get_spaceship_coords(type)
					if cmd.validate(game):
						valid_command.append(cmd)
				##判断做行动
				for action in actions.actions:
					var cmd = ActionCommand.new(player_id)
					cmd.action_type = action
					if cmd.validate(game):
						valid_command.append(cmd)
						
				for action in player.actions:
					var cmd = ActionCommand.new(player_id)
					cmd.action_type = action
					if cmd.validate(game):
						valid_command.append(cmd)
				
				##判断炸蛋
				for artifact in actions.artifacts:
					var cmd = ArtifactCommand.new(player_id)
					cmd.artifact_type = artifact
					if cmd.validate(game):
						valid_command.append(cmd)
				
				
				##判断pass
				var pass_cmd = PassCommand.new(player_id)
				if pass_cmd.validate(game):
					valid_command.append(pass_cmd)
				##判断联邦
				##需要单独写一套算法来计算可用联邦
				#var start_time3 = Time.get_ticks_msec()
				for federation in calculate_federation_combination(game,player):
					var cmd = FederationCommand.new(player_id)
					cmd.federations = federation
					if cmd.validate(game):
						valid_command.append(cmd)
				#var end_time3 = Time.get_ticks_msec()
				#print("联邦行动判断: ",end_time3-start_time3)
				#var end_time = Time.get_ticks_msec()
				#print("基础行动判断: ",end_time-start_time)
		if game_round.is_use_main_action:
			valid_command.append(EndTurnCommand.new(player_id))
	elif not game.get_player_pending_requests(player_id).is_empty():
		#var start_time = Time.get_ticks_msec()
		valid_command.append_array(get_valid_request_action(game,player_id,game.peek_request(player_id))) 
		#var end_time = Time.get_ticks_msec()
		#print("任务处理行动判断: ",end_time-start_time)
	return valid_command

static func get_valid_request_action(game:GameState,player_id:int,req:Dictionary)->Array[BaseCommand]:
	var map = game._board_state
	var game_round = game._round_state
	var research = game._research_state
	var player = game.get_player(player_id)
	var valid_command:Array[BaseCommand]
	
	var pending_request_type = req["request_type"]
	var source_type = req["source"]["source_type"]
	var type = req["source"]["type"]
	var level = req["source"]["level"]
	var request_id = req["request_id"]
	match pending_request_type:
		PendingRequestFactory.PendingRequestType.EFFECT:
			var effect_type = req["effect_type"]
			var effect_subtype = req["effect_subtype"]
			var action_ctx = BaseCommand.SourceContext.new()
			action_ctx.source_type = source_type
			action_ctx.subtype = type
			action_ctx.value = level
			match effect_type:
				BaseEffectConfig.EffectType.ACTION_ENHANCE:
					var cost_ctx = BuildSystem.BuildCostContext.new()
					match effect_subtype:
						ActionEnhanceConfig.ActionEnhanceType.TERRA:
							for coords in get_build_range(game,player,Enums.BuildingType.MINER,action_ctx,cost_ctx):
								if BuildSystem.validate_build(player,map,research,Enums.BuildingType.MINER,coords,action_ctx,cost_ctx):
									var cmd = BuildCommand.new(player_id,request_id)
									cmd.map_coords = coords
									cmd.building_type = Enums.BuildingType.MINER
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									if cmd.validate(game):
										valid_command.append(cmd)
						ActionEnhanceConfig.ActionEnhanceType.RANGE:
							for coords in get_build_range(game,player,Enums.BuildingType.MINER,action_ctx,cost_ctx):
								if BuildSystem.validate_build(player,map,research,Enums.BuildingType.MINER,coords,action_ctx,cost_ctx):
									var cmd = BuildCommand.new(player_id,request_id)
									cmd.map_coords = coords
									cmd.building_type = Enums.BuildingType.MINER
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									if cmd.validate(game):
										valid_command.append(cmd)
							for coords in get_build_range(game,player,Enums.BuildingType.GAIAFORMER,action_ctx,cost_ctx):
								if BuildSystem.validate_build_gaiaformer(player,map,research,Enums.BuildingType.GAIAFORMER,coords,action_ctx,cost_ctx):
									var cmd = BuildCommand.new(player_id,request_id)
									cmd.map_coords = coords
									cmd.building_type = Enums.BuildingType.GAIAFORMER
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									if cmd.validate(game):
										valid_command.append(cmd)
							for spaceship in Enums.SpaceshipType.values():
								var coords = map.get_spaceship_coords(spaceship)
								if BuildSystem.validate_enter_spaceship(player,map,research,coords,action_ctx,cost_ctx):
									var cmd = EnterSpaceshipCommand.new(player_id,request_id)
									cmd.coords = coords
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									if cmd.validate(game):
										valid_command.append(cmd)
						ActionEnhanceConfig.ActionEnhanceType.FAST_GAIA:
							for coords in get_build_range(game,player,Enums.BuildingType.GAIAFORMER,action_ctx,cost_ctx):
								if BuildSystem.validate_build_gaiaformer(player,map,research,Enums.BuildingType.GAIAFORMER,coords,action_ctx,cost_ctx):
									var cmd = BuildCommand.new(player_id,request_id)
									cmd.map_coords = coords
									cmd.building_type = Enums.BuildingType.GAIAFORMER
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									if cmd.validate(game):
										valid_command.append(cmd)
						ActionEnhanceConfig.ActionEnhanceType.ADVANCE:
							for research_type in player.research_level:
								var cmd = AdvanceCommand.new(player_id,request_id)
								cmd.research_type = research_type
								cmd.action_context.source_type = source_type
								cmd.action_context.subtype = type
								if cmd.validate(game):
									valid_command.append(cmd)						
						ActionEnhanceConfig.ActionEnhanceType.UPGRADE:
							var building_type = ConfigLoader.get_action_config(type).get_target_building()
							for coords in get_build_range(game,player,building_type,action_ctx,cost_ctx):
								if BuildSystem.validate_build(player,map,research,building_type,coords,action_ctx,cost_ctx):
									var cmd = BuildCommand.new(player_id,request_id)
									cmd.map_coords = coords
									cmd.building_type = building_type
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									if cmd.validate(game):
										valid_command.append(cmd)
				BaseEffectConfig.EffectType.SPECIAL_AWARD:
					if effect_subtype == Enums.SpecialGainType.GAIN_TECH_TILE:
						for tile in research.advanced_tech_tiles:
							var cmd = GainTechTileCommand.new(player_id,request_id)
							cmd.tech_tile_type = tile
							cmd.action_context.source_type = source_type
							cmd.action_context.subtype = type
							if cmd.validate(game):
								valid_command.append(cmd)
						for tile in research._public_random:
							var cmd = GainTechTileCommand.new(player_id,request_id)
							cmd.tech_tile_type = tile
							cmd.action_context.source_type = source_type
							cmd.action_context.subtype = type
							if cmd.validate(game):
								valid_command.append(cmd)
						for tile in research._spaceship_random:
							var cmd = GainTechTileCommand.new(player_id,request_id)
							cmd.tech_tile_type = tile
							cmd.action_context.source_type = source_type
							cmd.action_context.subtype = type
							if cmd.validate(game):
								valid_command.append(cmd)
					elif effect_subtype == Enums.SpecialGainType.SCORE_FEDERATION:
						for federation in player.federations:
							var cmd = ScoreFederationCommand.new(player_id,request_id)
							cmd.federation_type = federation[0]
							cmd.action_context.source_type = source_type
							cmd.action_context.subtype = type
							if cmd.validate(game):
								valid_command.append(cmd)
					elif effect_subtype == Enums.SpecialGainType.GAIN_FEDERATION:
						for federation in research.federations:
							var cmd = GainFederationCommand.new(player_id,request_id)
							cmd.federation_type = federation
							cmd.action_context.source_type = source_type
							cmd.action_context.subtype = type
							if cmd.validate(game):
								valid_command.append(cmd)
				BaseEffectConfig.EffectType.SPECIAL_MINER:
					var cost_ctx = BuildSystem.BuildCostContext.new()
					if source_type == Enums.PendingSourceType.RESEARCH_LEVEL:
						for coords in get_build_range(game,player,Enums.BuildingType.LOSTMINER,action_ctx,cost_ctx):
							if BuildSystem.validate_build_miner(player,map,research,Enums.BuildingType.LOSTMINER,coords,action_ctx,cost_ctx):
								var cmd = BuildCommand.new(player_id,request_id)
								cmd.map_coords = coords
								cmd.building_type = Enums.BuildingType.LOSTMINER
								cmd.action_context.source_type = source_type
								cmd.action_context.subtype = type
								cmd.action_context.value = level
								if cmd.validate(game):
									valid_command.append(cmd)
					else:
						for coords in get_build_range(game,player,Enums.BuildingType.MINER,action_ctx,cost_ctx):
							if BuildSystem.validate_build(player,map,research,Enums.BuildingType.MINER,coords,action_ctx,cost_ctx):
								var cmd = BuildCommand.new(player_id,request_id)
								cmd.map_coords = coords
								cmd.building_type = Enums.BuildingType.MINER
								cmd.action_context.source_type = source_type
								cmd.action_context.subtype = type
								cmd.action_context.value = level
								if cmd.validate(game):
									valid_command.append(cmd)
					
		PendingRequestFactory.PendingRequestType.COVER_TECH_TILE:
			for tile in player.tech_tiles:
				var cmd = GainTechTileCommand.new(player_id,request_id)
				cmd.tech_tile_type = tile
				cmd.action_context.source_type = source_type
				cmd.action_context.subtype = type
				if cmd.validate(game):
					valid_command.append(cmd)
		PendingRequestFactory.PendingRequestType.CHOOSE_BOOSTER:
			for booster in game_round.boosters:
				var cmd = BoosterCommand.new(player_id,request_id)
				cmd.booster_type = booster
				if cmd.validate(game):
					valid_command.append(cmd)
		PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
			var cost_ctx = BuildSystem.BuildCostContext.new()
			var action_ctx = BaseCommand.SourceContext.new()
			cost_ctx.building_free = true
			match req["special_action_type"]:
				Enums.SpecialActionType.PLACE_STATION:
					for coords in get_build_range(game,player,-1,action_ctx,cost_ctx):
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["coords"] = coords
						if cmd.validate(game):
							valid_command.append(cmd)
				Enums.SpecialActionType.SWAP_PLANETARY_INSTITUE:
					for coords in get_build_range(game,player,Enums.BuildingType.TRADING_CENTER,action_ctx,cost_ctx):
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["coords"] = coords
						if cmd.validate(game):
							valid_command.append(cmd)
				Enums.SpecialActionType.DOWNGRADE:
					for coords in get_build_range(game,player,Enums.BuildingType.TRADING_CENTER,action_ctx,cost_ctx):
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["coords"] = coords
						if cmd.validate(game):
							valid_command.append(cmd)
				Enums.SpecialActionType.ADVANCE_LOWEST_LEVEL:
					for research_type in player.research_level:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["type"] = research_type
						if cmd.validate(game):
							valid_command.append(cmd)
				Enums.SpecialActionType.PLACE_POWER_RING:
					for coords in get_build_range(game,player,Enums.BuildingType.TRADING_CENTER,action_ctx,cost_ctx):
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["coords"] = coords
						if cmd.validate(game):
							valid_command.append(cmd)
				Enums.SpecialActionType.PINK_GAIA:
					for coords in get_build_range(game,player,Enums.BuildingType.MINER,action_ctx,cost_ctx):
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["coords"] = coords
						if cmd.validate(game):
							valid_command.append(cmd)
		PendingRequestFactory.PendingRequestType.PASSIVE_CHARGE:
			for i in 2:
				var cmd = PassiveChargeCommand.new(player_id,request_id)
				cmd.accept= i
				cmd.num = req["value"]
				if cmd.validate(game):
					valid_command.append(cmd)
		PendingRequestFactory.PendingRequestType.POWER_INCOME:
			for order in _calculate_power_income_candidate_orders(player,req["value"]):
				var cmd = PowerIncomeCommand.new(player_id,request_id)
				cmd.order = order
				if cmd.validate(game):
					valid_command.append(cmd)
		PendingRequestFactory.PendingRequestType.FACTION_ABILITY:
			match req["ability_id"]:
				45:
					for i in 2:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["accept"] = i
						cmd.params["value"] = false
						if i== 1:
							for j in 2:
								cmd.params["value"] = j
								if cmd.validate(game):
									valid_command.append(cmd)
						else:
							if cmd.validate(game):
								valid_command.append(cmd)
				47:
					for i in 10:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["value"] = i
						if cmd.validate(game):
							valid_command.append(cmd)
						else:
							break
				48:
					var cmd = SpecialActionCommand.new(player_id,request_id)
					cmd.request = req
					##需要辅助算法计算换资源方式
					cmd.params["value"] = {Enums.ResourceType.CREDITS:Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER_GAIA))}
					if cmd.validate(game):
						valid_command.append(cmd)
				49:
					for action in player.faction_state:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = req
						cmd.params["value"] = action
						if cmd.validate(game):
							valid_command.append(cmd)
				20:
					var cmd1 = SpecialActionCommand.new(player_id,request_id)
					cmd1.request = req
					cmd1.params["type"] = req["param"]["type"]
					cmd1.params["value"] = true
					cmd1.params["id"] = req["param"]["id"]
					cmd1.params["times"] = req["param"]["times"]
					if cmd1.validate(game):
						valid_command.append(cmd1)
					var cmd2 = SpecialActionCommand.new(player_id,request_id)
					cmd2.request = req
					cmd2.params["type"] = req["param"]["type"]
					cmd2.params["value"] = false
					cmd2.params["id"] = req["param"]["id"]
					cmd2.params["times"] = req["param"]["times"]
					if cmd2.validate(game):
						valid_command.append(cmd2)
					
	return valid_command

##===========性能优化=================
##计算建筑可用地区
static func get_build_range(game:GameState,player:PlayerState,type:Enums.BuildingType,
	action_ctx:BaseCommand.SourceContext,cost_ctx:BuildSystem.BuildCostContext = BuildSystem.BuildCostContext.new())->Array[Vector2i]:
	var map = game._board_state
	var buildings = map.get_building_on_map(player.player_id).keys()
	var statelites = map.get_special_satellite_on_map(player.player_id)
	buildings.append_array(statelites)
	calculate_cost_context(game,action_ctx,cost_ctx)
	if not quick_building_cost(game,player,type,cost_ctx):
		return []
	if type != Enums.BuildingType.MINER and type != Enums.BuildingType.LOSTMINER and type != Enums.BuildingType.GAIAFORMER and type != -1:
		return buildings
	
	var navi_range = calculate_navi_range(game,player,cost_ctx)
	var total_range:Array[Vector2i]
	match type:
		Enums.BuildingType.MINER:
			for coords in navi_range:
				if map.get_tile_at_map(coords).get_planet() != -1:
					total_range.append(coords)
		Enums.BuildingType.LOSTMINER:
			for coords in navi_range:
				if map.get_tile_at_map(coords)._tile_type == Enums.TileType.SPACE and not map.get_tile_at_map(coords).has_satellite():
					total_range.append(coords)
		Enums.BuildingType.GAIAFORMER:
			for coords in navi_range:
				if map.get_tile_at_map(coords).get_planet() == Enums.PlanetType.PURPLE:
					total_range.append(coords)
		_:
			for coords in navi_range:
				if map.get_tile_at_map(coords)._tile_type == Enums.TileType.SPACE:
					total_range.append(coords)
	return total_range
##计算课航行范围
static func calculate_navi_range(game:GameState,player:PlayerState,
	cost_ctx:BuildSystem.BuildCostContext = BuildSystem.BuildCostContext.new())->Array[Vector2i]:
	var map = game._board_state
	var research = game._research_state
	var navi_level = research.get_tech_on_level(Enums.ResearchType.NAVIGATION,player.get_research_level(Enums.ResearchType.NAVIGATION)).get_navi_level()
	var buildings = map.get_building_on_map(player.player_id)
	var total_range:Array[Vector2i]
	for type in player.tech_tiles:
		if player.tech_tiles[type]:
			navi_level += ConfigLoader.get_tech_tile_config(type).get_navi_level()
	navi_level += cost_ctx.range_increase
	for i in player.get_resource_count(Enums.ResourceType.QIC):
		navi_level += 2
	for coords in buildings:
		if buildings[coords] == Enums.BuildingType.GAIAFORMER:
			if not total_range.has(coords):
				total_range.append(coords)
			continue
		for i in navi_level+1:
			var range_navi = HexCalculator.cube_ring_offset(coords,i)
			for pos in range_navi:
				if map.get_tiles().has(pos) and not total_range.has(pos):
					total_range.append(pos)
	
	return total_range
static func quick_building_cost(game:GameState,player:PlayerState,type:Enums.BuildingType,
	cost_ctx:BuildSystem.BuildCostContext = BuildSystem.BuildCostContext.new())->bool:
		if cost_ctx.building_free:
			return true
		var cost = ConfigLoader.get_building_config(type).cost.duplicate(true)
		if type == Enums.BuildingType.TRADING_CENTER:
			cost[Enums.ResourceType.CREDITS] -=3
		for resource in cost:
			if not ResourceSystem.validate_resource_spend(player,resource,cost[resource]):
				return false
		return true

static func calculate_cost_context(game:GameState,action_ctx:BaseCommand.SourceContext,cost_ctx:BuildSystem.BuildCostContext):
	match action_ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(action_ctx.subtype).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.TECH_TILE:
			ConfigLoader.get_tech_tile_config(action_ctx.subtype).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.RESEARCH_LEVEL:
			game._research_state.get_tech_on_level(action_ctx.subtype,action_ctx.value).get_build_enhance(cost_ctx)
		Enums.PendingSourceType.FEDERATION:
			ConfigLoader.get_federation_config(action_ctx.subtype).get_build_enhance(cost_ctx)
##计算联邦算法
static func calculate_federation_combination(game:GameState,player:PlayerState)->Array[Array]:
	var combination:Array[Array]
	var map = game._board_state
	var buildings = map.get_building_on_map(player.player_id).keys()
	var special_statelites = map.get_special_satellite_on_map(player.player_id)
	buildings.append_array(special_statelites)
	var buildings_in_federation:Array[Vector2i]
	
	for federation in map.get_federation(player.player_id):
		for pos in federation:
			if buildings.has(pos) and not buildings_in_federation.has(pos):
				buildings_in_federation.append(pos)
				buildings.erase(pos)
	
	#种族能力改变能量
	var federation_power = 7
	var federation_connect = false
	var federation_cost_override = false
	var federation_cost:Enums.ResourceType
	var special_satellite_power:int = 0
	for ability in player.abilities:
		federation_power = ConfigLoader.get_ability_config(ability).modify_federation_power(federation_power)
		special_satellite_power = ConfigLoader.get_ability_config(ability).modify_satellite_value(special_satellite_power)
		if ConfigLoader.get_ability_config(ability).override_federation_connected():
			federation_connect = true
		if ConfigLoader.get_ability_config(ability).override_federation_cost_type():
			federation_cost_override = true
			federation_cost = ConfigLoader.get_ability_config(ability).cost
	if federation_connect:
		federation_power = (map.get_federation(player.player_id).size()+1)*7
	
	##总能量判断
	if buildings.size() == 0:
		if federation_connect:
			return [buildings_in_federation]
		else:
			return []
	if federation_connect:
		if (FederationSystem.calculate_federations_total_power(buildings_in_federation,player,game) + 
			FederationSystem.calculate_federations_total_power(buildings,player,game) < federation_power):
			return []
	else:
		if FederationSystem.calculate_federations_total_power(buildings,player,game) < federation_power:
			return []
	
	##计算cluster
	var cluster_cache:Array[Vector2i]
	var clusters:Array[Dictionary]
	for coords in buildings:
		if cluster_cache.has(coords):
			continue
		var cluster = FederationSystem.get_building_cluster(player,map,coords)
		clusters.append({
			"buildings":cluster,
			"power":FederationSystem.calculate_federations_total_power(cluster,player,game)
		})
		for pos in cluster:
			cluster_cache.append(pos)
	##计算cluster合法组合
	var connected_federation_power:int
	if federation_connect:
		connected_federation_power  = FederationSystem.calculate_federations_total_power(buildings_in_federation,player,game)
	
	var valid_mask:Array[int]
	var n = clusters.size()
	var total_subsets = 1 << n
	for i in range(1,total_subsets):
		var current_power:int = 0
		for j in range(n):
			var mask = 1<<j
			if (i & mask) != 0:
				current_power += clusters[j]["power"]
		if federation_connect:
			current_power += connected_federation_power
		if current_power>=federation_power:
			valid_mask.append(i)
	#修剪
	var pruned_masks:Array[int]
	valid_mask.sort_custom(func(a,b):return _count_bits(a)<_count_bits(b))
	
	for mask in valid_mask:
		var is_superset = false
		for kept_mask in pruned_masks:
			if (kept_mask & mask) == kept_mask:
				is_superset = true
				break
		
		if not is_superset:
			pruned_masks.append(mask)
	
	#转回cluster
	var valid_combination:Array[Array]
	for mask in pruned_masks:
		var current_combo:Array[Vector2i]
		for j in range(n):
			if (mask & (1<<j)) != 0:
				current_combo.append_array(clusters[j]["buildings"])
		
		if federation_connect:
			current_combo.append_array(buildings_in_federation)
		valid_combination.append(current_combo)
	##计算可用的卫星数量
	var max_statellites_affordable = player.get_power_count()
	if federation_cost_override:
		max_statellites_affordable = player.get_resource_count(federation_cost)
	for combo in valid_combination:
		var path_result = FederationSystem.calculate_deep_BFS_federation_path(player,map,combo)
		if not path_result.is_empty() and FederationSystem._get_federation_satellites(player,map,path_result).size()<=max_statellites_affordable:
			combination.append(path_result)

	return combination
	
static func _count_bits(n:int)->int:
	var count:int = 0
	while n >0:
		count += n&1
		n >>= 1
	return count
##计算旋转地图算法

##计算魔力收入算法
## 用途：为 AI 的 POWER_INCOME 挂起任务生成少量高质量魔力收入顺序。
## 核心调用：get_valid_request_action() 在生成 PowerIncomeCommand 时调用。
## 说明：只搜索 GAIN_POWER1 与 CHARGE_POWER 的相对顺序，GAIN_POWER3 不影响后续充能，按原顺序追加到候选末尾。
static func _calculate_power_income_candidate_orders(player:PlayerState,power_income:Array[Vector2i],max_candidates:int = 3)->Array:
	var important_indices:Array[int] = []
	var delayed_indices:Array[int] = []
	for i in power_income.size():
		var income_type:int = power_income[i][0]
		if income_type == Enums.IncomeType.GAIN_POWER1 or income_type == Enums.IncomeType.CHARGE_POWER:
			important_indices.append(i)
		else:
			delayed_indices.append(i)
	
	if important_indices.is_empty():
		var default_order:Array[int] = []
		for i in power_income.size():
			default_order.append(i)
		return [default_order]
	
	var value_ctx = ResourceSystem.PowerValueContext.new()
	for ability in player.get_abilities():
		ability.modify_power_value(value_ctx)
	
	var start_state:Array[int] = _create_power_income_state(player)
	var candidate_orders:Array = []
	var score_modes:Array[int] = [
		POWER_INCOME_SCORE_IMMEDIATE,
		POWER_INCOME_SCORE_EFFICIENT,
		POWER_INCOME_SCORE_BALANCED,
	]
	for score_mode in score_modes:
		# 同一个收入列表用三套目标各搜一次：
		# 1. immediate 给“马上可花的 3 区豆”最高优先级；
		# 2. efficient 尽量避免本次充能点数溢出浪费；
		# 3. balanced 保留 2 区/1 区结构，给后续回合留弹性。
		var memo:Dictionary = {}
		var result:Dictionary = _search_power_income_order(
			power_income,
			important_indices,
			start_state,
			0,
			memo,
			value_ctx,
			score_mode
		)
		var full_order:Array[int] = []
		for index in result["order"]:
			full_order.append(index)
		full_order.append_array(delayed_indices)
		# 三套评分可能得到同一条顺序；去重后能避免 AI/MCTS 重复评估等价命令。
		_append_unique_power_income_order(candidate_orders,full_order)
		if candidate_orders.size() >= max_candidates:
			break
	return candidate_orders

## 用途：用记忆化 DFS 在指定评分模式下搜索最优魔力收入顺序。
## 核心调用：_calculate_power_income_candidate_orders() 分别以 immediate、efficient、balanced 三种模式调用。
static func _search_power_income_order(
	power_income:Array[Vector2i],
	important_indices:Array[int],
	state:Array[int],
	used_mask:int,
	memo:Dictionary,
	value_ctx:ResourceSystem.PowerValueContext,
	score_mode:int
)->Dictionary:
	var full_mask:int = (1 << important_indices.size()) - 1
	if used_mask == full_mask:
		return {
			"score":_score_power_income_state(state,value_ctx,score_mode),
			"order":[],
		}
	
	var key:String = _power_income_search_key(score_mode,used_mask,state)
	if memo.has(key):
		return memo[key]
	
	var best_score:float = -1.0e30
	var best_order:Array[int] = []
	for local_index in important_indices.size():
		var bit:int = 1 << local_index
		if (used_mask & bit) != 0:
			continue
		
		# used_mask 只针对 important_indices 的局部下标，order 里保存原始 power_income 下标，
		# 这样生成的 PowerIncomeCommand.order 可以直接交给 ResourceSystem.apply_power_income()。
		var income_index:int = important_indices[local_index]
		var next_state:Array[int] = _simulate_power_income_state(state,power_income[income_index])
		var next_result:Dictionary = _search_power_income_order(
			power_income,
			important_indices,
			next_state,
			used_mask | bit,
			memo,
			value_ctx,
			score_mode
		)
		var score:float = next_result["score"]
		if score > best_score:
			best_score = score
			best_order = [income_index]
			best_order.append_array(next_result["order"])
	
	var result:Dictionary = {
		"score":best_score,
		"order":best_order,
	}
	memo[key] = result
	return result

## 用途：从玩家当前魔力区构造轻量模拟状态，避免候选顺序搜索直接修改 PlayerState。
## 核心调用：_calculate_power_income_candidate_orders() 在搜索开始前调用。
static func _create_power_income_state(player:PlayerState)->Array[int]:
	return [
		player.powers[Enums.PowerArea.POWER1][PlayerState.PowerType.NORMAL],
		player.powers[Enums.PowerArea.POWER1][PlayerState.PowerType.SPECIAL],
		player.powers[Enums.PowerArea.POWER2][PlayerState.PowerType.NORMAL],
		player.powers[Enums.PowerArea.POWER2][PlayerState.PowerType.SPECIAL],
		player.powers[Enums.PowerArea.POWER3][PlayerState.PowerType.NORMAL],
		player.powers[Enums.PowerArea.POWER3][PlayerState.PowerType.SPECIAL],
		0,
	]

## 用途：在轻量状态上模拟单个魔力收入项。
## 核心调用：_search_power_income_order() 展开下一步顺序候选时调用。
static func _simulate_power_income_state(state:Array[int],income:Vector2i)->Array[int]:
	var next_state:Array[int] = state.duplicate()
	var income_type:int = income[0]
	var amount:int = income[1]
	match income_type:
		Enums.IncomeType.GAIN_POWER1:
			next_state[POWER_STATE_P1_NORMAL] += amount
		Enums.IncomeType.GAIN_POWER3:
			next_state[POWER_STATE_P3_NORMAL] += amount
		Enums.IncomeType.CHARGE_POWER:
			_charge_power_income_state(next_state,amount)
	return next_state

## 用途：在轻量状态上模拟 CHARGE_POWER，顺序必须和 ResourceSystem.apply_gain_resource(CHARGE_POWER) 保持一致。
## 核心调用：_simulate_power_income_state() 处理充能收入时调用。
static func _charge_power_income_state(state:Array[int],amount:int)->void:
	var rest:int = amount
	# 特殊豆先按现有规则移动，确保脑石等特殊魔力与实际结算一致。
	rest = _move_power_income_state(state,POWER_STATE_P1_SPECIAL,POWER_STATE_P2_SPECIAL,rest)
	rest = _move_power_income_state(state,POWER_STATE_P1_NORMAL,POWER_STATE_P2_NORMAL,rest)
	rest = _move_power_income_state(state,POWER_STATE_P2_SPECIAL,POWER_STATE_P3_SPECIAL,rest)
	rest = _move_power_income_state(state,POWER_STATE_P2_NORMAL,POWER_STATE_P3_NORMAL,rest)
	state[POWER_STATE_WASTED_CHARGE] += rest

## 用途：把一个魔力区的豆子移动到下一个区域，并返回未使用的充能点。
## 核心调用：_charge_power_income_state() 按 1->2、2->3 规则移动魔力豆时调用。
static func _move_power_income_state(state:Array[int],from:int,to:int,amount:int)->int:
	var moved:int = mini(state[from],amount)
	state[from] -= moved
	state[to] += moved
	return amount - moved

## 用途：按不同策略给模拟后的魔力状态打分，用于生成多个 AI 候选顺序。
## 核心调用：_search_power_income_order() 到达叶子状态时调用。
static func _score_power_income_state(state:Array[int],value_ctx:ResourceSystem.PowerValueContext,score_mode:int)->float:
	var p3_value:float = (
		state[POWER_STATE_P3_NORMAL] * value_ctx.normal_value
		+ state[POWER_STATE_P3_SPECIAL] * value_ctx.special_value
	)
	var p2_value:float = (
		state[POWER_STATE_P2_NORMAL] * value_ctx.normal_value
		+ state[POWER_STATE_P2_SPECIAL] * value_ctx.special_value
	)
	var p1_value:float = (
		state[POWER_STATE_P1_NORMAL] * value_ctx.normal_value
		+ state[POWER_STATE_P1_SPECIAL] * value_ctx.special_value
	)
	var wasted_charge:int = state[POWER_STATE_WASTED_CHARGE]
	match score_mode:
		POWER_INCOME_SCORE_EFFICIENT:
			# “少浪费”适合充能明显溢出的场景：宁可当前 3 区少一点，也尽量让本次收入被完整利用。
			return -wasted_charge * 1000000.0 + p3_value * 10000.0 + p2_value * 100.0 + p1_value
		POWER_INCOME_SCORE_BALANCED:
			# 折中方案让 2 区豆有较高权重，避免只为了当前 3 区最大而破坏下一次充能效率。
			return p3_value * 100000.0 + p2_value * 5000.0 + p1_value * 100.0 - wasted_charge * 2000.0
		_:
			# 默认方案模拟多数玩家直觉：当前能进入 3 区并可立即花费的魔力最重要。
			return p3_value * 1000000.0 + p2_value * 1000.0 + p1_value * 10.0 - wasted_charge

## 用途：构造 DFS 缓存 key，避免重复计算相同已用收入和相同魔力状态。
## 核心调用：_search_power_income_order() 查询和写入 memo 时调用。
static func _power_income_search_key(score_mode:int,used_mask:int,state:Array[int])->String:
	return "%d:%d:%d,%d,%d,%d,%d,%d,%d" % [
		score_mode,
		used_mask,
		state[POWER_STATE_P1_NORMAL],
		state[POWER_STATE_P1_SPECIAL],
		state[POWER_STATE_P2_NORMAL],
		state[POWER_STATE_P2_SPECIAL],
		state[POWER_STATE_P3_NORMAL],
		state[POWER_STATE_P3_SPECIAL],
		state[POWER_STATE_WASTED_CHARGE],
	]

## 用途：按顺序内容去重，避免三种评分模式生成重复 PowerIncomeCommand。
## 核心调用：_calculate_power_income_candidate_orders() 每生成一个完整 order 后调用。
static func _append_unique_power_income_order(orders:Array,order:Array[int])->void:
	var key:String = _power_income_order_key(order)
	for exist_order in orders:
		if _power_income_order_key(exist_order) == key:
			return
	orders.append(order)

## 用途：把 order 转成稳定字符串 key，供候选顺序去重。
## 核心调用：_append_unique_power_income_order() 比较两个顺序是否完全相同时调用。
static func _power_income_order_key(order:Array)->String:
	var parts:Array[String] = []
	for index in order:
		parts.append(str(index))
	return ",".join(parts)
##计算人类换资源算法
