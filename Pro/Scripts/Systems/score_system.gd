class_name ScoreSystem
#========常数=========
const RESEARCH_LEVEL_SCORE=4
const FINAL_RANK1 = 18
const FINAL_RANK2 = 12
const FINAL_RANK3 = 6
const FINAL_RANK4 = 0 

#=======核心函数=========
#-------validator------

#------calculator---------
static func calculate_trigger_score(player:PlayerState,game_round:RoundState)->Array[ScoreSourceContext]:
	var array:Array[ScoreSourceContext]
	#科技板
	for type in player.tech_tiles:
		if player.tech_tiles[type]:
			for effect in ConfigLoader.get_tech_tile_config(type).effect_config:
				if effect.effect_type == BaseEffectConfig.EffectType.SCORE_EFFECT:
					effect = effect as ScoreEffectConfig
					if effect.way == ScoreEffectConfig.GainType.EACH and effect.resource_type == Enums.IncomeType.GAIN_VP:
						var trigger = ScoreSourceContext.new()
						trigger.effect_config = effect
						if ConfigLoader.get_tech_tile_config(type).tech_tile_area == Enums.TechTileArea.ADVANCED_TECH:
							trigger.source = Enums.ScoringType.ADVANCED_TECH
						else:
							trigger.source = Enums.ScoringType.STANDARD_TECH
						array.append(trigger)
	#回合计分
	if game_round.current_round<1:
		return array
	var effect = game_round.get_current_round_scoring().effect_config
	if effect.effect_type == BaseEffectConfig.EffectType.SCORE_EFFECT:
		effect = effect as ScoreEffectConfig
		if effect.way == ScoreEffectConfig.GainType.EACH and effect.resource_type == Enums.IncomeType.GAIN_VP:
			var trigger = ScoreSourceContext.new()
			trigger.effect_config = effect
			trigger.source = Enums.ScoringType.ROUND_SCORE
			array.append(trigger)	

	return array
static func calculate_pass_score(player:PlayerState)->Array[ScoreSourceContext]:
	var array:Array[ScoreSourceContext]
	#科技板
	for type in player.tech_tiles:
		if player.tech_tiles[type]:
			for effect in ConfigLoader.get_tech_tile_config(type).effect_config:
				if effect.effect_type == BaseEffectConfig.EffectType.SCORE_EFFECT:
					effect = effect as ScoreEffectConfig
					if effect.way == ScoreEffectConfig.GainType.PASS and effect.resource_type == Enums.IncomeType.GAIN_VP:
						var pass_score = ScoreSourceContext.new()
						pass_score.effect_config = effect
						if ConfigLoader.get_tech_tile_config(type).tech_tile_area == Enums.TechTileArea.ADVANCED_TECH:
							pass_score.source = Enums.ScoringType.ADVANCED_TECH
						else:
							pass_score.source = Enums.ScoringType.STANDARD_TECH
						array.append(pass_score)
	#助推板
	for type in player.booster:
		for effect in ConfigLoader.get_booster_config(type).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.SCORE_EFFECT:
				effect = effect as ScoreEffectConfig
				if effect.way == ScoreEffectConfig.GainType.PASS and effect.resource_type == Enums.IncomeType.GAIN_VP:
					var pass_score = ScoreSourceContext.new()
					pass_score.effect_config = effect
					pass_score.source = Enums.ScoringType.ROUND_BOOSTER
					array.append(pass_score)
	return array
static func calculate_player_condition(player:PlayerState,map:BoardState,condition:ScoreEffectConfig.ConditionType)->int:
	match condition:
		ScoreEffectConfig.ConditionType.MINER:
			return MapSystem.calculate_player_miner_count(player,map)
		ScoreEffectConfig.ConditionType.TRADING_CENTER:
			return MapSystem.calculate_player_trading_center_count(player,map)
		ScoreEffectConfig.ConditionType.RESEARCH_LAB:
			return MapSystem.calculate_player_research_lab_count(player,map)
		ScoreEffectConfig.ConditionType.BIG_BUILDING:
			return MapSystem.calculate_player_big_building_count(player,map)
		ScoreEffectConfig.ConditionType.BUILDING:
			return MapSystem.calculate_player_building_count(player,map)
		ScoreEffectConfig.ConditionType.BUILDING_IN_FEDERATION:
			return MapSystem.calculate_player_buildings_count_in_federation(player,map)
		ScoreEffectConfig.ConditionType.GAIAFORMER:
			return player.get_gaia_count()
		ScoreEffectConfig.ConditionType.GREEN:
			return MapSystem.calculate_specific_type_count(player,map,Enums.PlanetType.GREEN)
		ScoreEffectConfig.ConditionType.PINK:
			return MapSystem.calculate_specific_type_count(player,map,Enums.PlanetType.PINK)
		ScoreEffectConfig.ConditionType.FEDERATION:
			return player.federations.size()
		ScoreEffectConfig.ConditionType.TYPE:
			return MapSystem.calculate_player_type_count(player,map).size()
		ScoreEffectConfig.ConditionType.DEEPSPACE:
			return MapSystem.calculate_player_deepspace_count(player,map).size()
		ScoreEffectConfig.ConditionType.SECTOR:
			return MapSystem.calculate_player_sector_count(player,map).size()
		ScoreEffectConfig.ConditionType.SATELLITE:
			return MapSystem.calculate_statellite_count(player,map)
		ScoreEffectConfig.ConditionType.TECH_TILE:
			return player.tech_tiles.size()
		ScoreEffectConfig.ConditionType.STANDARD_TECH_TILE:
			var count = 0
			for type in player.tech_tiles:
				if ConfigLoader.get_tech_tile_config(type).tech_tile_area != Enums.TechTileArea.ADVANCED_TECH:
					count +=1 
			return count
		ScoreEffectConfig.ConditionType.ADVANCED_TECH_TILE:
			var count = 0
			for type in player.tech_tiles:
				if ConfigLoader.get_tech_tile_config(type).tech_tile_area == Enums.TechTileArea.ADVANCED_TECH:
					count +=1 
			return count
		ScoreEffectConfig.ConditionType.LEVELS_ABOVE_3:
			var count = 0
			for type in player.research_level:
				if player.get_research_level(type) >=3:
					count +=1
			return count
		ScoreEffectConfig.ConditionType.GAIA_LEVEL:
			return player.get_research_level(Enums.ResearchType.GAIA_PROJECT)
		ScoreEffectConfig.ConditionType.SCI_LEVEL:
			return player.get_research_level(Enums.ResearchType.SCIENCE)
		ScoreEffectConfig.ConditionType.ECO_LEVEL:
			return player.get_research_level(Enums.ResearchType.ECONOMY)
		ScoreEffectConfig.ConditionType.BIG_BUILDING_DISTANCE:
			return MapSystem.calculat_player_farthest_distance_between_big_building(player,map)
	return 0
static func calculate_research_level_score(player:PlayerState)->int:
	var count = 0
	for type in player.research_level:
		if player.get_research_level(type) >=3:
			count += player.get_research_level(type)-2
	return count*RESEARCH_LEVEL_SCORE
static func calculate_remaining_resource_score(player:PlayerState)->int:
	var resource = (player.get_resource_count(Enums.ResourceType.CREDITS)
		+player.get_resource_count(Enums.ResourceType.ORE)
		+player.get_resource_count(Enums.ResourceType.KNOWLEDGE)
		+player.get_resource_count(Enums.ResourceType.QIC))
	return int(resource / 3)
##计算终局计分情况
static func calculate_final_score(player:PlayerState,game:GameState)->int:
	var total_score:int =0
	var rank_score = [FINAL_RANK1,FINAL_RANK2,FINAL_RANK3,FINAL_RANK4]
	for n in 2:
		var result_score:Dictionary[int,int]
		var player_score:Array[Vector2i]## [0]表示id [1]表示个数
		#计算玩家终局计数
		for id in game._players:
			player_score.append(Vector2i(id,calculate_player_condition(game.get_player(id),game._board_state,
				ConfigLoader.get_final_scoring_config(game._round_state._final_scoring_random[n]).score_condition)))
		player_score.sort_custom(func(a,b):return a[1]>b[1])
		
		var i = 0
		while i <player_score.size():
			var j = i
			var group_total_reward = 0
			while j <player_score.size() and player_score[j][1] == player_score[i][1]:
				if j < rank_score.size():
					group_total_reward += rank_score[j]
				j += 1
			var group_size = j-i
			var average_reward:int = group_total_reward/group_size
			
			for k in range(i,j):
				result_score[player_score[k][0]] = average_reward
			i = j
		total_score += result_score[player.player_id]
	return total_score
#-------excutor---------
static func apply_change_vp(player:PlayerState,num:int,source:Enums.ScoringType):
	player.add_resource(Enums.ResourceType.VP,num)
	if player.score_breakdown.has(source):
		player.score_breakdown[source] += num
	else:
		player.score_breakdown[source] = num
static func apply_trigger_score(player:PlayerState,game_round:RoundState,trigger_type:ScoreEffectConfig.ConditionType):
	var trigger_array = calculate_trigger_score(player,game_round)
	for trigger in trigger_array:
		if trigger.effect_config.condition == trigger_type:
			apply_change_vp(player,trigger.effect_config.count_value,trigger.source)
static func apply_pass_score(player:PlayerState,map:BoardState):
	var pass_array = calculate_pass_score(player)
	for pass_score in pass_array:
		var num = calculate_player_condition(player,map,pass_score.effect_config.condition)
		apply_change_vp(player,num*pass_score.effect_config.count_value,pass_score.source)
class ScoreSourceContext:
	var effect_config:ScoreEffectConfig
	var source:Enums.ScoringType
