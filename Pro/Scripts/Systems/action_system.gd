##特殊行动和圣物相关系统
class_name ActionSystem
#=======常数==========
const ARTIFACT_COST = 6
#=========核心函数========
#--------validator-------
static func validate_action(player:PlayerState,action:ActionState,type:Enums.ActionType)->bool:
	var action_area = ConfigLoader.get_action_config(type).action_area
	##判断行动是否可用
	if action_area == Enums.ActionArea.PUBLIC:
		if not action.actions.has(type):
			return false
		if not action.actions[type]:
			return false
	elif action_area == Enums.ActionArea.SPACESHIP:
		if not action.actions.has(type):
			return false
		if not action.actions[type]:
			return false
		if not player.spaceship.has(action.get_spaceship_type_of_action(type)):
			return false
		##玩家是否进入舰队
	else:
		if not player.actions.has(type):
			return false
		if not player.actions[type]:
			return false
	#判断玩家资源否足够
	var cost = ConfigLoader.get_action_config(type).cost
	for resource in cost:
		if not ResourceSystem.validate_resource_spend(player,resource,cost[resource]):
			return false
	return true
static func validate_artifact(player:PlayerState,action:ActionState,type:Enums.ArtifactType)->bool:
	#是否有次圣物
	if not action.artifacts.has(type):
		return false
	if not action.artifacts[type]:
		return false
	if not player.spaceship.has(Enums.SpaceshipType.NAUTILAKS):
		return false
	#玩家是否够魔力豆
	if not ResourceSystem.validate_special_cost(player,Enums.SpecialCostType.DISCARD_POWER,ARTIFACT_COST):
		return false
	return true
static func validate_choose_booster(game_round:RoundState,type:Enums.BoosterType)->bool:
	#是否有空余主推板
	if not game_round.boosters.has(type):
		return false
	if not game_round.boosters[type]:
		return false
	return true
#--------calculator-------

#-------excutor---------
static func apply_action_power_spend(player:PlayerState,game:GameState,type:Enums.ActionType)->bool:
	var is_power_cost:bool = false
	var power_cost:int = 0
	var cost = ConfigLoader.get_action_config(type).cost
	for resource in cost:
		if resource == Enums.ResourceType.POWER:
			power_cost = cost[resource]
			is_power_cost = true
	if not is_power_cost:
		return  apply_action(player,game,type)
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_power_spend(player,power_cost):
			#添加玩家选择任务
			var params:Dictionary = {
				"type":BaseCommand.CommandType.ACTION,
				"id":type,
				"times":1,
			}
			var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.FACTION,-1)
			game.push_request(player.player_id,PendingRequestFactory.create_faction_ability_pending_request(source_ctx,20,params)) 
			return true
	return apply_action(player,game,type)
static func apply_action(player:PlayerState,game:GameState,type:Enums.ActionType,special_first:bool = true)->bool:
	var action = game._action_state
	if not validate_action(player,action,type):
		return false
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.ACTION,
		type,
		5,
		special_first
		)
	var is_cost_now = true
	var is_qic_action = false
	for effect in ConfigLoader.get_action_config(type).effect_config:
		if (
			effect.effect_type == BaseEffectConfig.EffectType.ACTION_ENHANCE 
			or effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_AWARD
			or effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER
			or effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_ACTION
		):
			is_cost_now = false
		if effect.effect_type == BaseEffectConfig.EffectType.SCORE_EFFECT:
			is_qic_action = true
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	if is_cost_now:
		var cost = ConfigLoader.get_action_config(type).cost
		for resource in cost:
			ResourceSystem.apply_spend_resource(player,resource,cost[resource],special_first)
		if not action.take_action(type):
			player.take_action(type)
		if is_qic_action:
			ScoreSystem.apply_trigger_score(player,game._round_state,ScoreEffectConfig.ConditionType.QIC_ACTION)
	return true
static func apply_artifact(player:PlayerState,game:GameState,type:Enums.ArtifactType)->bool:
	var action = game._action_state
	if not validate_artifact(player,action,type):
		return false
	##玩家花费
	ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.DISCARD_POWER,ARTIFACT_COST)
	var type_count = MapSystem.calculate_player_type_count(player,game._board_state).size()
	player.gain_artifact(type)
	action.take_artifact(type)
	var source_ctx = PendingRequestFactory.create_source_context(
		player.player_id,
		Enums.PendingSourceType.ARTIFACT,
		type,
		type_count
		)
	##圣物效果
	for effect in ConfigLoader.get_artifact_config(type).effect_config:
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	return true
static func apply_choose_booster(player:PlayerState,game:GameState,type:Enums.BoosterType)->bool:
	var game_round = game._round_state
	if not validate_choose_booster(game_round,type):
		return false
	for booster in player.booster:
		game_round.boosters[booster] = true
		#删除助推板行动
		for effect in ConfigLoader.get_booster_config(booster).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.ACTION_GAIN:
				effect = effect as ActionGainConfig
				player.remove_action(effect.action_gain.action_type)
	player.choose_booster(type)
	#获得助推板奖励
	var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.PASS,type)
	for effect in ConfigLoader.get_booster_config(type).effect_config:
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	game_round.boosters[type] = false
	
	game.pop_request(player.player_id)
	return true
