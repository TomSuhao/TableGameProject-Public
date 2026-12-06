class_name FactionSystem

#===========核心函数==========
#---------validator-----------
static func validate_faction(player:PlayerState,game:GameState,type:Enums.FactionType)->bool:
	for id in game._players:
		if id == player.player_id:
			continue
		var other = game.get_player(id)
		if other.get_faction().faction_type != Enums.FactionType.NONE and other.get_faction().get_home_planet() == ConfigLoader.get_faction_config(type).get_home_planet():
			return false
	return true
#----------calculator=--------
static func calculate_planet_terraforming(player:PlayerState,game:GameState)->Dictionary[Enums.PlanetType,int]:
	var terra:Dictionary[Enums.PlanetType,int]={
		Enums.PlanetType.BLUE:1,
		Enums.PlanetType.RED:1,
		Enums.PlanetType.ORANGE:1,
		Enums.PlanetType.YELLOW:1,
		Enums.PlanetType.BROWN:1,
		Enums.PlanetType.GREY:1,
		Enums.PlanetType.WHITE:1,
		Enums.PlanetType.CYAN:3,
		Enums.PlanetType.PINK:-1,
		Enums.PlanetType.PURPLE:-1,
		Enums.PlanetType.GREEN:1,
		Enums.PlanetType.BLACK:-1,
	}
	terra[Enums.PlanetType.GREEN] = player.get_faction().get_green_cost()
	if player.get_faction().get_terraforming_type() == Enums.TerraformingType.HOME:
		var home_planet = player.get_faction().get_home_planet()
		for planet in PlanetConfig.PLANET_CYCLE:
			var idx_from = PlanetConfig.PLANET_CYCLE.find(home_planet)
			var idx_to = PlanetConfig.PLANET_CYCLE.find(planet)
			var distance = abs(idx_from-idx_to)
			terra[planet] = min(distance,PlanetConfig.PLANET_CYCLE.size()-distance)
	elif player.get_faction().get_terraforming_type() == Enums.TerraformingType.SAME:
		for planet in PlanetConfig.PLANET_CYCLE:
			terra[planet] = player.get_faction().terraforming_board.same_value
	return terra
static func calculate_dynamic_terraforming(game:GameState):
	##每次都要计算一次根据玩家计算改造
	var dynamic_players:Array[int]##根据玩家改造
	var chosen_planet:Array[Enums.PlanetType]
	var planet_point:int = 0
	var planet_random = game._board_state._faction_random
	##收集场上数据
	for player_id in game._round_state.turn_order:
		var player = game.get_player(player_id)
		if player.get_faction().faction_type == Enums.FactionType.NONE:
			continue
		if PlanetConfig.PLANET_CYCLE.has(player.get_faction().get_home_planet()):
			chosen_planet.append(player.get_faction().get_home_planet())
		if player.get_faction().get_terraforming_type() == Enums.TerraformingType.PLAYER:
			dynamic_players.append(player_id)
	##赋值
	for player_id in dynamic_players:
		var player = game.get_player(player_id)
		var terra:Dictionary[Enums.PlanetType,int]={
			Enums.PlanetType.BLUE:1,
			Enums.PlanetType.RED:1,
			Enums.PlanetType.ORANGE:1,
			Enums.PlanetType.YELLOW:1,
			Enums.PlanetType.BROWN:1,
			Enums.PlanetType.GREY:1,
			Enums.PlanetType.WHITE:1,
			Enums.PlanetType.CYAN:3,
			Enums.PlanetType.PINK:-1,
			Enums.PlanetType.PURPLE:-1,
			Enums.PlanetType.GREEN:1,
			Enums.PlanetType.BLACK:-1,
		}
		for planet in chosen_planet:
			terra[planet] = 3
		for i in 3-chosen_planet.size():
			var addition_planet = planet_random[planet_point]
			while chosen_planet.has(addition_planet) and planet_point<planet_random.size():
				planet_point += 1
				addition_planet = planet_random[planet_point]
			terra[addition_planet] = 3
			planet_point += 1
		player.planet_terraforming = terra
#----------excutor------------
static func apply_faction(player:PlayerState,game:GameState,type:Enums.FactionType)->bool:
	if not validate_faction(player,game,type):
		return false
	player.faction = type
	#初始化资源
	for resource in  player.get_faction().get_base_resource():
		player.resources[resource] = player.get_faction().get_base_resource()[resource]
		if resource == Enums.ResourceType.VP:
			player.score_breakdown[Enums.ScoringType.BEGIN_SCORE] = player.resources[resource]
	for area in  player.get_faction().get_base_power():
		player.powers[area][PlayerState.PowerType.NORMAL] = player.get_faction().get_base_power()[area]
	#初始化改造等级
	player.planet_terraforming = calculate_planet_terraforming(player,game)
	calculate_dynamic_terraforming(game)
	#初始化能力
	for ability in player.get_faction().facton_ability:
		var effect = UnloackAbilityConfig.new()
		effect.unlock_ability = ability
		var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.FACTION,-1)
		EffectSystem.apply_immediate_effect(player,game,effect,source_ctx)
	return true
