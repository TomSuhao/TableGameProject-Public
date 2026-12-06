##科技相关系统
class_name ResearchSystem
#=========常数===========
const ADVANCE_COST = 4
#==========核心函数=========
#---------validator--------
static func validate_advance_level(player:PlayerState,research:ResearchState,type:Enums.ResearchType,ctx:BaseCommand.SourceContext)->bool:
	var cost_ctx = AdvanceCostContext.new()
	var action_cost:Dictionary[Enums.ResourceType,int]
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_advance_enhance(cost_ctx)
			action_cost =  ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
		Enums.PendingSourceType.TECH_TILE:
			cost_ctx.advance_free = true
		Enums.PendingSourceType.FACTION:
			cost_ctx.advance_free = true
	##是否被种族能力禁止
	var level_forbidden = false
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_advance_level(type):
			level_forbidden = true
			return false
	
	var level = player.get_research_level(type)
	#是否科技满级
	if level == 5:
		return false
	if level == 4:
		#是否有人达到5级
		if research.has_player_level_5(type):
			return false
		#是否有可用联邦片
		elif player.get_federation_available_count() == 0:
				return false
				
   #检查是否够资源
	var cost:Dictionary[Enums.ResourceType,int]
	cost[Enums.ResourceType.KNOWLEDGE] = ADVANCE_COST
	if cost_ctx.advance_free:
		cost[Enums.ResourceType.KNOWLEDGE] = 0
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		if not ResourceSystem.validate_resource_spend(player,resource,cost[resource]):
			return false
	return true
static func validate_gain_tech_tile(player:PlayerState,research:ResearchState,type:Enums.TechTileType)->bool:
	var tech_tile_area = ConfigLoader.get_tech_tile_config(type).tech_tile_area
	match tech_tile_area:
		Enums.TechTileArea.PUBLIC_STANDARD_TECH:
			if player.tech_tiles.has(type):
				return false
		Enums.TechTileArea.SPACESHIP_STANDARD_TECH:
			if player.tech_tiles.has(type) or not player.spaceship.has(research.get_spaceship_type_of_tech_tile(type)):
				return false
		Enums.TechTileArea.ADVANCED_TECH:
			if not research.advanced_tech_tiles.has(type):
				return false
			#玩家是否达到高科要求
			if research.get_research_type_of_advance_tech_tile(type) == -1:
				var addition_board = research.get_addition_tech_board()
				if not addition_board.is_satisfy_condition(player):
					return false
			else:
				if player.get_research_level(research.get_research_type_of_advance_tech_tile(type)) <4:
					return false	
			#是否科技板被拿了或者没有联邦片
			if not research.advanced_tech_tiles[type] or player.get_federation_available_count()==0 or player.get_standard_tech_tile_available_count() ==0 :
				return false
		_:
			return false
	return true

static func validate_cover_tech_tile(player:PlayerState,type:Enums.TechTileType):
	if not player.tech_tiles.has(type):
		return false
	var tech_tile_area = ConfigLoader.get_tech_tile_config(type).tech_tile_area
	if tech_tile_area == Enums.TechTileArea.ADVANCED_TECH:
		return false
	else:
		if not player.tech_tiles[type]:
			return false
	return true
#----------calculator--------

#---------excutor---------
static func apply_advance_level(player:PlayerState,game:GameState,type:Enums.ResearchType,ctx:BaseCommand.SourceContext)->bool:
	var research = game._research_state
	if not validate_advance_level(player,research,type,ctx):
		return false
	var cost_ctx = AdvanceCostContext.new()
	var action_cost:Dictionary[Enums.ResourceType,int]
	var special_first = ctx.first
	match ctx.source_type:
		Enums.PendingSourceType.ACTION:
			ConfigLoader.get_action_config(ctx.subtype).get_advance_enhance(cost_ctx)
			action_cost =  ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
			if not game._action_state.take_action(ctx.subtype):
				player.take_action(ctx.subtype)
			game.pop_request(player.player_id)
		Enums.PendingSourceType.TECH_TILE:
			cost_ctx.advance_free = true
			game.pop_request(player.player_id)
		Enums.PendingSourceType.FACTION:
			cost_ctx.advance_free = true
			
	##花费资源
	var cost:Dictionary[Enums.ResourceType,int]
	cost[Enums.ResourceType.KNOWLEDGE] = ADVANCE_COST
	if cost_ctx.advance_free:
		cost[Enums.ResourceType.KNOWLEDGE] = 0
	for resource in action_cost:
		if cost.has(resource):
			cost[resource] += action_cost[resource]
		else:
			cost[resource] = action_cost[resource]
	for resource in cost:
		ResourceSystem.apply_spend_resource(player,resource,cost[resource],special_first)
	if  player.get_research_level(type) == 4:
		player.flip_federation()
	##升级科技
	player.advance_level(type)
	##升到3级奖励
	if player.get_research_level(type) == 3:
		for income in research.get_level_3_award():
			ResourceSystem.apply_gain_resource(player,income,research.get_level_3_award()[income],Enums.ScoringType.TECH_LEVEL_GAIN)
	##如果到5级更新状态
	if player.get_research_level(type) == 5:
		research.reseach_level_5[type] = false
	##获得科技奖励
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.RESEARCH_LEVEL,
		type,
		player.get_research_level(type))
	for effect in research.get_tech_on_level(type,player.get_research_level(type)).effect_config:
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	##触发得分
	ScoreSystem.apply_trigger_score(player,game._round_state,ScoreEffectConfig.ConditionType.ADVANCE)
	return true

static func apply_gain_tech_tile(player:PlayerState,game:GameState,type:Enums.TechTileType,ctx:BaseCommand.SourceContext)->bool:
	var research = game._research_state
	if not validate_gain_tech_tile(player,research,type):
		return false
	var tech_tile_area = ConfigLoader.get_tech_tile_config(type).tech_tile_area
	##如果是特殊行动,花费
	if ctx.source_type == Enums.PendingSourceType.ACTION:
		var action_cost:Dictionary[Enums.ResourceType,int] =  ConfigLoader.get_action_config(ctx.subtype).get_action_cost()
		for resource in action_cost:
			ResourceSystem.apply_spend_resource(player,resource,action_cost[resource])
		if not game._action_state.take_action(ctx.subtype):
			player.take_action(ctx.subtype)
		ScoreSystem.apply_trigger_score(player,game._round_state,ScoreEffectConfig.ConditionType.QIC_ACTION)
	##玩家获得科技板
	player.gain_tech_tile(type)
	if tech_tile_area == Enums.TechTileArea.ADVANCED_TECH:
		player.flip_federation()
	game.pop_request(player.player_id)
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.TECH_TILE,
		type,
		)
	##玩家获得升级奖励
	if research.get_research_type_of_tech_tile(type) != -1:
		var advance_ctx = BaseCommand.SourceContext.new()
		advance_ctx.source_type = Enums.PendingSourceType.FACTION##为了防止把挂起任务清理掉，换成了不清理的类型
		apply_advance_level(player,game,research.get_research_type_of_tech_tile(type),advance_ctx)
	else:
		var effect = ActionEnhanceConfig.new()
		effect.action_enhance[ActionEnhanceConfig.ActionEnhanceType.ADVANCE] = 0
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
		if ActionGenerator.get_all_valid_actions(game,player.player_id).size() == 0:
			game.pop_request(player.player_id)
	##科技板效果
	#单独处理双铲板
	if type == Enums.TechTileType.TERRA2_M and !player.is_building_available(Enums.BuildingType.MINER):
		pass
	else:
		for effect in ConfigLoader.get_tech_tile_config(type).effect_config:
			EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	##高科覆盖科技板
	if tech_tile_area == Enums.TechTileArea.ADVANCED_TECH:
		research.take_advanced_tech_tile(type)
		game.push_request(player.player_id,PendingRequestFactory.create_cover_tech_tile_pending_request(source_ctx))
	return true
static func apply_cover_tech_tile(player:PlayerState,game:GameState,type:Enums.TechTileType)->bool:
	if not validate_cover_tech_tile(player,type):
		return false
	player.cover_tech_tile(type)
	for effect in ConfigLoader.get_tech_tile_config(type).effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.ACTION_GAIN:
			effect = effect as ActionGainConfig
			player.remove_action(effect.action_gain.action_type)
	game.pop_request(player.player_id)
	return true
class AdvanceCostContext:
	var advance_free:bool = false
