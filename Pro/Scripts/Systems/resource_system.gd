##资源模块相关系统
class_name ResourceSystem

#========核心函数============
#-------Validator------------
##验证是否能消耗资源
static func validate_resource_spend(player:PlayerState,type:Enums.ResourceType,num:int)->bool:
	if type == Enums.ResourceType.POWER:
		var context = PowerValueContext.new()
		for ability in player.get_abilities():
			ability.modify_power_value(context)
		var powers = player.get_power_count_in_area(Enums.PowerArea.POWER3)
		var power_count = (powers[PlayerState.PowerType.NORMAL]*context.normal_value+
			powers[PlayerState.PowerType.SPECIAL]*context.special_value)
		if power_count>=num:
			return true
		else:
			return false
	else:
		return player.resources[type]>=num
##验证是否能满足特殊消耗
static func validate_special_cost(player:PlayerState,type:Enums.SpecialCostType,num:int)->bool:
	match type:
		Enums.SpecialCostType.DESTORY_GAIA:
			return player.get_gaia_available_count()>=num
		Enums.SpecialCostType.GAIA_POWER:
			return player.get_power_count()>=num
		Enums.SpecialCostType.GAIA_POWER2:
			return Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER2))>=num 
		Enums.SpecialCostType.GAIA_POWER3:
			return Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER3))>=num
		Enums.SpecialCostType.DISCARD_POWER:
			return player.get_power_count()>=num
		Enums.SpecialCostType.DISCARD_POWER2:
			return Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER2))>=num 
		Enums.SpecialCostType.DISCARD_POWER_GAIA:
			return Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER_GAIA))>=num 
		Enums.SpecialCostType.GAIA_GAIA:
			return player.get_gaia_available_count()>=num
	return false
static func validate_passive_charge(player:PlayerState,game:GameState,accept:bool)->bool:
	if game.get_player_pending_requests(player.player_id).is_empty():
		return false
	var pending_request = game.peek_request(player.player_id)
	if pending_request["request_type"] != PendingRequestFactory.PendingRequestType.PASSIVE_CHARGE:
		return false
	
	#if accept:
		#var cost = pending_request["value"] - 1
		#if not validate_resource_spend(player,Enums.ResourceType.VP,cost):
			#return false
	#
	return true
static func validate_power_income(player:PlayerState,game:GameState,order:Array[int])->bool:
	if game.get_player_pending_requests(player.player_id).is_empty():
		return false
	var pending_request = game.peek_request(player.player_id)
	if pending_request["request_type"] != PendingRequestFactory.PendingRequestType.POWER_INCOME:
		return false
	if pending_request["value"].size() != order.size():
		return false
	for n in order.size():
		if not order.has(n):
			return false
	return true
static func validate_exchange(player:PlayerState,exchange_id:int,times:int)->bool:
	if not player.exchanges.has(exchange_id):
		return false
	if times <= 0:
		return false
	##验证资源
	var cost = ConfigLoader.get_exchange_config(exchange_id).cost
	var special_cost = ConfigLoader.get_exchange_config(exchange_id).special_cost
	
	for resource in cost:
		if not validate_resource_spend(player,resource,cost[resource]*times):
			return false
	
	for resource in special_cost:
		if not validate_special_cost(player,resource,special_cost[resource]*times):
			return false
	return true
#-------Calculator-----------
##计算消耗能量豆的方式,返回普通和特殊能量豆消耗[普通，特殊]
static func calculate_power_spend(player:PlayerState,num:int,special_first:bool = true)->Array[int]:
	var context = PowerValueContext.new()
	for ability in player.get_abilities():
		ability.modify_power_value(context)
	var spend_array:Array[int]
	var powers = player.get_power_count_in_area(Enums.PowerArea.POWER3)
	var best_waste = 99
	var best_special = 0
	var best_normal = 0
	var found:bool = false
	for special_use in range(0,powers[1]+1):
		var normal_use:int
		var waste:int
		
		if context.special_value*special_use >= num:
			normal_use = 0
			waste  = context.special_value*special_use - num
		else:
			var need_normal = num- context.special_value*special_use
			if need_normal <= powers[0]*context.normal_value:
				normal_use = ceili(float(need_normal)/float(context.normal_value))
				waste = context.special_value*special_use + context.normal_value*normal_use-num
			else:
				continue
		
		if not found:
			found = true
			best_normal = normal_use
			best_special = special_use
			continue
		
		if special_first:
			if normal_use < best_normal:
				best_normal = normal_use
				best_special = special_use
		else:
			if normal_use > best_normal:
				best_normal = normal_use
				best_special = special_use
	
	spend_array = [best_normal,best_special]
	return spend_array
static func calculate_power_charge_capacity(player:PlayerState)->int:
	var power = 0
	power += Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER1))*2
	power += Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER2))
	return power
##计算收入，返回收入字典
static func calculate_income(player:PlayerState,research:ResearchState,round:RoundState)->Dictionary[Enums.IncomeType,int]:
	var income:Dictionary[Enums.IncomeType,int] ={
		Enums.IncomeType.GAIN_CREDITS:0,
		Enums.IncomeType.GAIN_ORE:0,
		Enums.IncomeType.GAIN_KNOWLEDGE:0,
		Enums.IncomeType.GAIN_QIC:0,
		Enums.IncomeType.GAIN_VP:0,
		Enums.IncomeType.GAIN_POWER1:0,
		Enums.IncomeType.GAIN_POWER3:0,
		Enums.IncomeType.CHARGE_POWER:0,
	}
	#计算基础收入
	for type in player.get_faction().get_base_income():
		income[type] += player.get_faction().get_base_income()[type]
	#计算建筑收入
	for n in player.buildings_isbuild[Enums.BuildingType.MINER].size():
		if player.buildings_isbuild[Enums.BuildingType.MINER][n]:
			for type in player.get_faction().building_board.miner_income:
				income[type] += player.get_faction().building_board.miner_income[type][n]
	for n in player.buildings_isbuild[Enums.BuildingType.TRADING_CENTER].size():
		if player.buildings_isbuild[Enums.BuildingType.TRADING_CENTER][n]:
			for type in player.get_faction().building_board.trading_center_income:
				income[type] += player.get_faction().building_board.trading_center_income[type][n]
	for n in player.buildings_isbuild[Enums.BuildingType.RESEARCH_LAB].size():
		if player.buildings_isbuild[Enums.BuildingType.RESEARCH_LAB][n]:
			for type in player.get_faction().building_board.research_lab_income:
				income[type] += player.get_faction().building_board.research_lab_income[type][n]
	if player.buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][0]:
		for type in player.get_faction().building_board.academies_income:
			income[type] += player.get_faction().building_board.academies_income[type]
	if player.buildings_isbuild[Enums.BuildingType.PLANETARY_INSTITUE][0]:
		for type in player.get_faction().building_board.planetary_institue_income:
			income[type] += player.get_faction().building_board.planetary_institue_income[type]
	#计算科技收入
	var tech_income = research.get_tech_on_level(Enums.ResearchType.ECONOMY,player.get_research_level(Enums.ResearchType.ECONOMY)).get_income()
	for type in tech_income:
		income[type] += tech_income[type]
	tech_income = research.get_tech_on_level(Enums.ResearchType.SCIENCE,player.get_research_level(Enums.ResearchType.SCIENCE)).get_income()
	for type in tech_income:
		income[type] += tech_income[type]
	#计算助推板收入 在个人行动未结束之前，不计算收入
	if  not round.current_round_phase == RoundState.RoundPhaseType.ACTION or round.pass_order.has(player.player_id):
		for booster in player.booster:
			var booster_income = ConfigLoader.get_booster_config(booster).get_income()
			for type in booster_income:
				income[type] += booster_income[type]
	#计算科技版收入
	for tile in player.tech_tiles:
		if player.tech_tiles[tile]:
			var tile_income = ConfigLoader.get_tech_tile_config(tile).get_income()
			for type in tile_income:
				income[type] += tile_income[type]
	#计算圣物收入
	for artifact in player.artifacts:
		var artifact_income = ConfigLoader.get_artifact_config(artifact).get_income()
		for type in artifact_income:
			income[type] += artifact_income[type]
	return income
##计算能量收入数组，Array[Vector2i(Enums.Incometype,int)]
static func calculate_power_income(player:PlayerState,research:ResearchState)->Array[Vector2i]:
	var power_income:Array[Vector2i]
	#计算基础收入
	for type in player.get_faction().get_base_income():
		if is_power_income_type(type):
			power_income.append(Vector2i(type,player.get_faction().get_base_income()[type]))
	#计算建筑收入
	for n in player.buildings_isbuild[Enums.BuildingType.MINER].size():
		if player.buildings_isbuild[Enums.BuildingType.MINER][n]:
			for type in player.get_faction().building_board.miner_income:
				if is_power_income_type(type):
					power_income.append(Vector2i(type,player.get_faction().building_board.miner_income[type][n]))
	for n in player.buildings_isbuild[Enums.BuildingType.TRADING_CENTER].size():
		if player.buildings_isbuild[Enums.BuildingType.TRADING_CENTER][n]:
			for type in player.get_faction().building_board.trading_center_income:
				if is_power_income_type(type):
					power_income.append(Vector2i(type,player.get_faction().building_board.trading_center_income[type][n]))
	for n in player.buildings_isbuild[Enums.BuildingType.RESEARCH_LAB].size():
		if player.buildings_isbuild[Enums.BuildingType.RESEARCH_LAB][n]:
			for type in player.get_faction().building_board.research_lab_income:
				if is_power_income_type(type):
					power_income.append(Vector2i(type,player.get_faction().building_board.research_lab_income[type][n]))
	if player.buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][0]:
		for type in player.get_faction().building_board.academies_income:
			if is_power_income_type(type):
				power_income.append(Vector2i(type,player.get_faction().building_board.academies_income[type]))
	if player.buildings_isbuild[Enums.BuildingType.PLANETARY_INSTITUE][0]:
		for type in player.get_faction().building_board.planetary_institue_income:
			if is_power_income_type(type):
					power_income.append(Vector2i(type,player.get_faction().building_board.planetary_institue_income[type]))
	#计算科技收入
	var tech_income = research.get_tech_on_level(Enums.ResearchType.ECONOMY,player.get_research_level(Enums.ResearchType.ECONOMY)).get_income()
	for type in tech_income:
		if is_power_income_type(type):
			power_income.append(Vector2i(type,tech_income[type]))
	tech_income = research.get_tech_on_level(Enums.ResearchType.SCIENCE,player.get_research_level(Enums.ResearchType.SCIENCE)).get_income()
	for type in tech_income:
		if is_power_income_type(type):
			power_income.append(Vector2i(type,tech_income[type]))
	#计算助推板收入
	for booster in player.booster:
		var booster_income = ConfigLoader.get_booster_config(booster).get_income()
		for type in booster_income:
			if is_power_income_type(type):
				power_income.append(Vector2i(type,booster_income[type]))
	#计算科技版收入
	for tile in player.tech_tiles:
		if player.tech_tiles[tile]:
			var tile_income = ConfigLoader.get_tech_tile_config(tile).get_income()
			for type in tile_income:
				if is_power_income_type(type):
					power_income.append(Vector2i(type,tile_income[type]))
	#计算圣物收入
	for artifact in player.artifacts:
		var artifact_income = ConfigLoader.get_artifact_config(artifact).get_income()
		for type in artifact_income:
			if is_power_income_type(type):
					power_income.append(Vector2i(type,artifact_income[type]))
	return power_income
static func is_power_income_type(type:Enums.IncomeType)->bool:
	return type == Enums.IncomeType.CHARGE_POWER or type == Enums.IncomeType.GAIN_POWER1 or type == Enums.IncomeType.GAIN_POWER3
#---------executor-----------##只执行，不做验证
##消耗资源，如果资源不够返回false
static func apply_spend_resource(player:PlayerState,type:Enums.ResourceType,num:int,special_first:bool = true)->bool:
	if not validate_resource_spend(player,type,num):
		return false
	elif type == Enums.ResourceType.POWER:
		var spend_array = calculate_power_spend(player,num,special_first)
		player.remove_power(Enums.PowerArea.POWER3,spend_array[0],PlayerState.PowerType.NORMAL)
		player.remove_power(Enums.PowerArea.POWER3,spend_array[1],PlayerState.PowerType.SPECIAL)
		player.add_power(Enums.PowerArea.POWER1,spend_array[0],PlayerState.PowerType.NORMAL)
		player.add_power(Enums.PowerArea.POWER1,spend_array[1],PlayerState.PowerType.SPECIAL)
		return true
	else:
		player.remove_resource(type,num)
		return true
##处理特殊消耗资源，如果资源不够则返回false
static func apply_special_cost(player:PlayerState,type:Enums.SpecialCostType,num:int)->bool:
	if not validate_special_cost(player,type,num):
		return false
	match type:
		Enums.SpecialCostType.DESTORY_GAIA:
			for n in num:
				player._destroy_gaia()
			return true
		Enums.SpecialCostType.GAIA_POWER:
			var res = _gaia_power(player,PlayerState.PowerType.NORMAL,num)
			if res>0:
				_gaia_power(player,PlayerState.PowerType.SPECIAL,res)
			return true
		Enums.SpecialCostType.GAIA_POWER2:
			var gaia  = min(player.powers[Enums.PowerArea.POWER2][PlayerState.PowerType.NORMAL],num)
			var res = num-gaia
			player.remove_power(Enums.PowerArea.POWER2,gaia,PlayerState.PowerType.NORMAL)
			if res>0:
				player.remove_power(Enums.PowerArea.POWER2,res,PlayerState.PowerType.SPECIAL)
			
			player.add_power(Enums.PowerArea.POWER_GAIA,gaia,PlayerState.PowerType.NORMAL)
			player.add_power(Enums.PowerArea.POWER_GAIA,res,PlayerState.PowerType.SPECIAL)
			return true
		Enums.SpecialCostType.GAIA_POWER3:
			var gaia  = min(player.powers[Enums.PowerArea.POWER3][PlayerState.PowerType.NORMAL],num)
			var res = num-gaia
			player.remove_power(Enums.PowerArea.POWER3,gaia,PlayerState.PowerType.NORMAL)
			if res>0:
				player.remove_power(Enums.PowerArea.POWER3,res,PlayerState.PowerType.SPECIAL)
			
			player.add_power(Enums.PowerArea.POWER_GAIA,gaia,PlayerState.PowerType.NORMAL)
			player.add_power(Enums.PowerArea.POWER_GAIA,res,PlayerState.PowerType.SPECIAL)
			return true
		Enums.SpecialCostType.DISCARD_POWER:
			var res = _discard_power(player,PlayerState.PowerType.NORMAL,num)
			if res>0:
				_discard_power(player,PlayerState.PowerType.SPECIAL,res)
			return true
		Enums.SpecialCostType.DISCARD_POWER2:
			var discard  = min(player.powers[Enums.PowerArea.POWER2][PlayerState.PowerType.NORMAL],num)
			var res = num-discard
			player.remove_power(Enums.PowerArea.POWER2,discard,PlayerState.PowerType.NORMAL)
			if res>0:
				player.remove_power(Enums.PowerArea.POWER2,res,PlayerState.PowerType.SPECIAL)
			return true
		Enums.SpecialCostType.DISCARD_POWER_GAIA:
			var discard  = min(player.powers[Enums.PowerArea.POWER_GAIA][PlayerState.PowerType.NORMAL],num)
			var res = num-discard
			player.remove_power(Enums.PowerArea.POWER_GAIA,discard,PlayerState.PowerType.NORMAL)
			if res>0:
				player.remove_power(Enums.PowerArea.POWER_GAIA,res,PlayerState.PowerType.SPECIAL)
			return true
		Enums.SpecialCostType.GAIA_GAIA:
			for n in num:
				player.place_building(Enums.BuildingType.GAIAFORMER)
				player.gaia_in_gaia_power += 1
			return true
	return false	
##获得资源
static func apply_gain_resource(player:PlayerState,type:Enums.IncomeType,num:int,source:Enums.ScoringType):
	match type:
		Enums.IncomeType.GAIN_CREDITS:
			player.add_resource(Enums.ResourceType.CREDITS,num)
		Enums.IncomeType.GAIN_ORE:
			player.add_resource(Enums.ResourceType.ORE,num)
		Enums.IncomeType.GAIN_KNOWLEDGE:
			player.add_resource(Enums.ResourceType.KNOWLEDGE,num)
		Enums.IncomeType.GAIN_QIC:
			var q_forbidden = false
			for id in player.abilities:
				if ConfigLoader.get_ability_config(id).override_gain_qic():
					q_forbidden = true
			if q_forbidden:
				player.add_resource(Enums.ResourceType.ORE,num)
			else:
				player.add_resource(Enums.ResourceType.QIC,num)
		Enums.IncomeType.GAIN_VP:
			ScoreSystem.apply_change_vp(player,num,source)
		Enums.IncomeType.GAIN_POWER1:
			player.add_power(Enums.PowerArea.POWER1,num)
		Enums.IncomeType.GAIN_POWER3:
			player.add_power(Enums.PowerArea.POWER3,num)
		Enums.IncomeType.GAIN_POWER_GAIA:
			player.add_power(Enums.PowerArea.POWER_GAIA,num)
		Enums.IncomeType.CHARGE_POWER:
			var res = _charge_power_for_one_area(player,Enums.PowerArea.POWER1,PlayerState.PowerType.SPECIAL,num)
			res = _charge_power_for_one_area(player,Enums.PowerArea.POWER1,PlayerState.PowerType.NORMAL,res)
			res = _charge_power_for_one_area(player,Enums.PowerArea.POWER2,PlayerState.PowerType.SPECIAL,res)
			_charge_power_for_one_area(player,Enums.PowerArea.POWER2,PlayerState.PowerType.NORMAL,res)
			

##获得收入 字典key：收入类型，value：收入数值 不考虑能量豆收入
static func apply_gain_income(player:PlayerState,income:Dictionary[Enums.IncomeType,int]):
	for type in income:
		if (
			type  != Enums.IncomeType.GAIN_POWER1 and type != Enums.IncomeType.GAIN_POWER3
			and type != Enums.IncomeType.CHARGE_POWER
			):
				apply_gain_resource(player,type,income[type],Enums.ScoringType.TECH_LEVEL_GAIN)
##收入盖亚区能量
static func apply_gain_gaia(player:PlayerState,game:GameState):
	#if is_faction_ability:
		#for ability in player.abilities:
			#ConfigLoader.get_ability_config(ability).on_apply_gaia(player,game)
		#if not game.get_player_pending_requests(player.player_id).is_empty():
			#return
	for n in player.gaia_in_gaia_power:
		player.withdraw_building(Enums.BuildingType.GAIAFORMER)
	player.gaia_in_gaia_power = 0
	var return_area = player.get_faction().get_gaia_return_area()
	for type in player.powers[Enums.PowerArea.POWER_GAIA]:
		var num = player.get_power_count_in_area(Enums.PowerArea.POWER_GAIA)[type]
		player.remove_power(Enums.PowerArea.POWER_GAIA,num,type)
		player.add_power(return_area,num,type)
static func apply_passive_charge(player:PlayerState,game:GameState,accept:bool)->bool:
	if not validate_passive_charge(player,game,accept):
		return false
	var pending_request = game.peek_request(player.player_id)
	#var addition_award:Dictionary[Enums.IncomeType,int]
	if accept:
		#for ability in player.abilities:
			#var gain =  ConfigLoader.get_ability_config(ability).apply_passive_charge_addition_gain()
			#for resource in gain:
				#if addition_award.has(resource):
					#addition_award[resource] += gain[resource]
				#else:
					#addition_award[resource] = gain[resource]
		#重新计算可以吸收的魔力
		var value = pending_request["value"]
		value = mini(value,ResourceSystem.calculate_power_charge_capacity(player))
		value = mini(value,player.get_resource_count(Enums.ResourceType.VP)+1)
		var cost = maxi(value - 1,0)
		
		
		#if addition_award.has(Enums.IncomeType.GAIN_POWER1):
			#game.pop_request(player.player_id)
			#var power_income:Array[Vector2i]
			#power_income.append(Vector2i(Enums.IncomeType.CHARGE_POWER,cost+1))
			#power_income.append(Vector2i(Enums.IncomeType.GAIN_POWER1,addition_award[Enums.IncomeType.GAIN_POWER1]))
			#if addition_award.has(Enums.IncomeType.CHARGE_POWER):
				#power_income.append(Vector2i(Enums.IncomeType.CHARGE_POWER,addition_award[Enums.IncomeType.CHARGE_POWER]))
			#var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.NONE,-1)
			#game.push_request(player.player_id,PendingRequestFactory.create_power_income_pending_request(source_ctx,power_income))
			#ScoreSystem.apply_change_vp(player,-cost,Enums.ScoringType.PASSIVE_POWER_CHARGE)
			#return true
				#
				#
		#for resource in addition_award:
			#ResourceSystem.apply_gain_resource(player,resource,addition_award[resource],Enums.ScoringType.PASSIVE_POWER_CHARGE)
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.CHARGE_POWER,cost+1,Enums.ScoringType.PASSIVE_POWER_CHARGE)
		ScoreSystem.apply_change_vp(player,-cost,Enums.ScoringType.PASSIVE_POWER_CHARGE)
	
	game.pop_request(player.player_id)
	return true
##按照order顺序去收入魔力
static func apply_power_income(player:PlayerState,game:GameState,order:Array[int])->bool:
	if not validate_power_income(player,game,order):
		return false
	var pending_request = game.peek_request(player.player_id)
	var power_income = pending_request["value"]
	for n in order.size():
		apply_gain_resource(player,power_income[order[n]][0],power_income[order[n]][1],Enums.ScoringType.TECH_LEVEL_GAIN)
	
	game.pop_request(player.player_id)
	return true
static func apply_exchange_power_spend(game:GameState,player:PlayerState,exchange_id:int,times:int)->bool:
	var is_power_cost:bool = false
	var power_cost:int = 0
	var cost = ConfigLoader.get_exchange_config(exchange_id).cost
	for resource in cost:
		if resource == Enums.ResourceType.POWER:
			power_cost = cost[resource]
			is_power_cost = true
	if not is_power_cost:
		return apply_exchange(player,exchange_id,times)
		
	for ability in player.abilities:
		if ConfigLoader.get_ability_config(ability).override_power_spend(player,power_cost*times):
			#添加玩家选择任务
			var params:Dictionary = {
				"type":BaseCommand.CommandType.EXCHANGE,
				"id":exchange_id,
				"times":times,
			}
			var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.FACTION,-1)
			game.push_request(player.player_id,PendingRequestFactory.create_faction_ability_pending_request(source_ctx,20,params))
			return true
	return apply_exchange(player,exchange_id,times)
static func apply_exchange(player:PlayerState,exchange_id:int,times:int,special_first:bool = true)->bool:
	if not validate_exchange(player,exchange_id,times):
		return false
	var gain = ConfigLoader.get_exchange_config(exchange_id).gain
	var cost = ConfigLoader.get_exchange_config(exchange_id).cost
	var special_cost = ConfigLoader.get_exchange_config(exchange_id).special_cost
	if exchange_id == 8:
		for ability in player.abilities:
			if ConfigLoader.get_ability_config(ability).override_burn_charge_power():
				ConfigLoader.get_ability_config(ability).apply_burn_charge_power(player,times)
				return true
	for resource in cost:
		apply_spend_resource(player,resource,cost[resource]*times,special_first)
	for resource in special_cost:
		apply_special_cost(player,resource,special_cost[resource]*times)
	for resource in gain:
		apply_gain_resource(player,resource,gain[resource]*times,Enums.ScoringType.FACTION_ABILITY)
	return true
##计算能量豆收入，需要选择顺序的挂起任务
static func apply_choose_power_income(player:PlayerState,game:GameState):
	var research = game._research_state
	var income = calculate_income(player,research,game._round_state)
	var power_income =calculate_power_income(player,research)
	if income[Enums.IncomeType.CHARGE_POWER] == 0:
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER1,income[Enums.IncomeType.GAIN_POWER1],Enums.ScoringType.TECH_LEVEL_GAIN)
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER3,income[Enums.IncomeType.GAIN_POWER3],Enums.ScoringType.TECH_LEVEL_GAIN)
	elif income[Enums.IncomeType.GAIN_POWER1] == 0:
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER3,income[Enums.IncomeType.GAIN_POWER3],Enums.ScoringType.TECH_LEVEL_GAIN)
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.CHARGE_POWER,income[Enums.IncomeType.CHARGE_POWER],Enums.ScoringType.TECH_LEVEL_GAIN)
	##如果转魔能全部转满，则不需要选择
	elif income[Enums.IncomeType.CHARGE_POWER] >= calculate_power_charge_capacity(player) + income[Enums.IncomeType.GAIN_POWER1]*2:
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER1,income[Enums.IncomeType.GAIN_POWER1],Enums.ScoringType.TECH_LEVEL_GAIN)
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER3,income[Enums.IncomeType.GAIN_POWER3],Enums.ScoringType.TECH_LEVEL_GAIN)
		ResourceSystem.apply_gain_resource(player,Enums.IncomeType.CHARGE_POWER,income[Enums.IncomeType.CHARGE_POWER],Enums.ScoringType.TECH_LEVEL_GAIN)
	else:
		var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.NONE,-1)
		game.push_request(player.player_id,PendingRequestFactory.create_power_income_pending_request(source_ctx,power_income))
#=============内部函数=====================
#------------辅助计算----------------------
##将一个类型的能量豆放进盖亚区，返回还需要多少豆子，0为满足要求
static func _gaia_power(player:PlayerState,type:PlayerState.PowerType,num:int)->int:
	var res = num
	var gaia
	if player.powers[Enums.PowerArea.POWER1][type]>0:
		gaia = min(player.powers[Enums.PowerArea.POWER1][type],res)
		player.remove_power(Enums.PowerArea.POWER1,gaia,type)
		res -= gaia
	
	if player.powers[Enums.PowerArea.POWER2][type]>0 and res>0:
		gaia = min(player.powers[Enums.PowerArea.POWER2][type],res)
		player.remove_power(Enums.PowerArea.POWER2,gaia,type)
		res -= gaia
	
	if player.powers[Enums.PowerArea.POWER3][type]>0 and res>0:
		gaia = min(player.powers[Enums.PowerArea.POWER3][type],res)
		player.remove_power(Enums.PowerArea.POWER3,gaia,type)
		res -= gaia
	
	player.add_power(Enums.PowerArea.POWER_GAIA,num-res,type)
	return res
##将一个类型的能量豆弃掉，返回还需要多少豆子，0为满足要求
static func _discard_power(player:PlayerState,type:PlayerState.PowerType,num:int)->int:
	var res = num
	var discard
	if player.powers[Enums.PowerArea.POWER1][type]>0:
		discard = min(player.powers[Enums.PowerArea.POWER1][type],res)
		player.remove_power(Enums.PowerArea.POWER1,discard,type)
		res -= discard
	
	if player.powers[Enums.PowerArea.POWER2][type]>0 and res>0:
		discard = min(player.powers[Enums.PowerArea.POWER2][type],res)
		player.remove_power(Enums.PowerArea.POWER2,discard,type)
		res -= discard
	
	if player.powers[Enums.PowerArea.POWER3][type]>0 and res>0:
		discard = min(player.powers[Enums.PowerArea.POWER3][type],res)
		player.remove_power(Enums.PowerArea.POWER3,discard,type)
		res -= discard
	return res
##充能一个区域的能量豆
static func _charge_power_for_one_area(player:PlayerState,area:Enums.PowerArea,type:PlayerState.PowerType,num:int)->int:
	var res = num
	var charge
	charge = min(player.powers[area][type],res)
	if area == Enums.PowerArea.POWER1:
		player.remove_power(area,charge,type)
		player.add_power(Enums.PowerArea.POWER2,charge,type)
	elif area == Enums.PowerArea.POWER2:
		player.remove_power(area,charge,type)
		player.add_power(Enums.PowerArea.POWER3,charge,type)
	res = num-charge
	return res

#=========内置类==============
class PowerValueContext:
	var normal_value:int = 1
	var special_value:int = 1

	
