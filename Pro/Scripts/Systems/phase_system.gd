##处理回合推进工具类
class_name PhaseSystem

static func check_and_advance_phase(game:GameState):
	var game_round = game._round_state
	##如果有挂起任务，所有回合切换不执行
	if not game.is_pending_requests_empty():
		return 
	match game.current_game_phase:
		GameState.GamePhaseType.LOBBY:
			game.set_current_game_phase(GameState.GamePhaseType.ROTATE_SECTOR)
			_build_rotate_map_queue(game)
			check_and_advance_phase(game)
		GameState.GamePhaseType.ROTATE_SECTOR:
			if game_round.is_phase_triggered:
				if not _pop_next_player(game):
					#转好图之后切换状态
					game.set_current_game_phase(GameState.GamePhaseType.CHOOSE_FACTION)
					_build_choose_faction_queue(game)
					check_and_advance_phase(game)
		GameState.GamePhaseType.CHOOSE_FACTION:
			if game_round.is_phase_triggered:
				if not _pop_next_player(game):
					#如果所有人都选好了种族，则切换状态
					game.set_current_game_phase(GameState.GamePhaseType.PLACE_BUILDING)
					_build_place_building_queue(game)
					check_and_advance_phase(game)
		GameState.GamePhaseType.PLACE_BUILDING:
			if game_round.is_phase_triggered:
				if not _pop_next_player(game):
					#如果所有人都放置了建筑，则切换状态
					game.set_current_game_phase(GameState.GamePhaseType.CHOOSE_BOOSTER)
					_build_choose_booster_queue(game)
					check_and_advance_phase(game)
		GameState.GamePhaseType.CHOOSE_BOOSTER:
			if game_round.is_phase_triggered:
				if not _pop_next_player(game):
					#如果所有人都选好了助推板，则切换状态
					game.set_current_game_phase(GameState.GamePhaseType.GAME_ROUND)
					game_round.set_current_round_phase(RoundState.RoundPhaseType.BEGIN)
					game_round.set_current_round(1)
					game_round.set_player_order_index(0)
					check_and_advance_phase(game)
		GameState.GamePhaseType.GAME_ROUND:
			match game_round.current_round_phase:
				RoundState.RoundPhaseType.BEGIN:
					if not game_round.is_phase_triggered:
						##处理种族行动
						for id in game._players:
							for ability in game.get_player(id).abilities:
								ConfigLoader.get_ability_config(ability).on_round_phase(game_round.current_round_phase,game.get_player(id),game)
						game_round.is_phase_triggered = true
						check_and_advance_phase(game)
					else:
						game_round.is_phase_triggered = false
						game_round.set_current_round_phase(RoundState.RoundPhaseType.INCOME)
						check_and_advance_phase(game)
				RoundState.RoundPhaseType.INCOME:
					if not game_round.is_phase_triggered:
						for id in game._players:
							var income = ResourceSystem.calculate_income(game.get_player(id),game._research_state,game._round_state)
							ResourceSystem.apply_gain_income(game.get_player(id),income)
							ResourceSystem.apply_choose_power_income(game.get_player(id),game)
						game_round.is_phase_triggered = true
						check_and_advance_phase(game)
					else:
						game_round.is_phase_triggered = false
						game_round.set_current_round_phase(RoundState.RoundPhaseType.GAIA)
						_build_gaia_phase_queue(game)
						check_and_advance_phase(game)
				RoundState.RoundPhaseType.CLEAN_UP:
					#重置行动，计算新的顺序
					if _clean_up_round(game):
						game_round.set_current_round_phase(RoundState.RoundPhaseType.BEGIN)
					else:
						apply_game_end(game)
						game.set_current_game_phase(GameState.GamePhaseType.GAME_END)
					check_and_advance_phase(game)
				RoundState.RoundPhaseType.ACTION:
					#如果完成了玩家完成了主要行动并提交
					if game_round.is_phase_triggered:
						if not _advance_to_next_player(game):
							#如果所有人都pass，则切换状态
							game_round.set_current_round_phase(RoundState.RoundPhaseType.CLEAN_UP)
							check_and_advance_phase(game)
				RoundState.RoundPhaseType.GAIA:
					if game_round.phase_queue.is_empty():
						game_round.is_phase_triggered = true
					elif not game_round.is_phase_triggered:
						var current_player = game.get_player(game_round.phase_queue.front())
						for ability in current_player.abilities:
							ConfigLoader.get_ability_config(ability).on_round_phase(game_round.current_round_phase,current_player,game)
					if game_round.is_phase_triggered:
					#盖亚阶段行动
						if not _pop_next_player(game):
							for id in game._players:
								ResourceSystem.apply_gain_gaia(game.get_player(id),game)
							#切换盖亚星球
							MapSystem.apply_gaia_phase(game._board_state)
							game_round.set_current_round_phase(RoundState.RoundPhaseType.ACTION)
							game_round.set_player_order_index(0)
							check_and_advance_phase(game)
						else:
							var current_player = game.get_player(game_round.phase_queue.front())
							for ability in current_player.abilities:
								ConfigLoader.get_ability_config(ability).on_round_phase(game_round.current_round_phase,current_player,game)
				
static func _advance_to_next_player(game:GameState)->bool:
	var game_round = game._round_state
	game_round.is_use_main_action = false
	game_round.is_phase_triggered = false
	var player_num = game_round.turn_order.size()
	if game.current_game_phase == GameState.GamePhaseType.GAME_ROUND:
		for i in range(1,player_num+1):
			var next_index = (game_round.player_order_index + i)%player_num
			var next_player = game_round.turn_order[next_index]
			if not game_round.pass_order.has(next_player):
				game_round.player_order_index = next_index
				return true
	return false
static func _pop_next_player(game:GameState)->bool:
	var game_round = game._round_state
	var queue = game_round.phase_queue
	game_round.is_use_main_action = false
	game_round.is_phase_triggered = false
	queue.pop_front()
	return not queue.is_empty()
static func  _build_gaia_phase_queue(game:GameState):
	var game_round = game._round_state
	for id in game_round.turn_order:
		for ability in game.get_player(id).abilities:
			if ConfigLoader.get_ability_config(ability).override_special_round_phase(game.get_player(id),RoundState.RoundPhaseType.GAIA):
				if ability == 47:
					game_round.phase_queue.push_front(id)
				else:
					game_round.phase_queue.append(id)
				break
static func _build_choose_faction_queue(game:GameState):
	var game_round = game._round_state
	game_round.phase_queue = game_round.turn_order.duplicate()
static func _build_place_building_queue(game:GameState):
	var game_round = game._round_state
	var turn_order = game_round.turn_order
	var queue:Array[int]
	var ivits_player_id = -1
	var xenos_player_id = -1
	var pink_id = -1
	var cyan_id = -1
	for id in turn_order:
		if game.get_player(id).faction == Enums.FactionType.IVITS:
			ivits_player_id = id
		if game.get_player(id).faction == Enums.FactionType.XENOS:
			xenos_player_id = id
		if game.get_player(id).get_faction().get_home_planet() == Enums.PlanetType.PINK:
			pink_id = id
		if game.get_player(id).get_faction().get_home_planet() == Enums.PlanetType.CYAN:
			cyan_id = id
	#第一轮顺序摆放
	for id in turn_order:
		if id != ivits_player_id and id != pink_id and id != cyan_id:
			queue.append(id)
	var reverse_order = turn_order.duplicate()
	reverse_order.reverse()
	#第一轮逆序摆放
	for id in reverse_order:
		if id != ivits_player_id and id != pink_id and id != cyan_id:
			queue.append(id)
	#第一轮异空摆放
	if xenos_player_id != -1:
		queue.append(xenos_player_id)
	
	#第二轮粉星和青星摆放
	for id in turn_order:
		if id == pink_id or id == cyan_id:
			queue.append(id)
	#第三轮蜂人摆放
	if ivits_player_id != -1:
		queue.append(ivits_player_id)
		
	game_round.phase_queue = queue
static func _build_choose_booster_queue(game:GameState):
	var game_round = game._round_state
	var queue = game_round.turn_order.duplicate()
	queue.reverse()
	game_round.phase_queue = queue
static func _build_rotate_map_queue(game:GameState):
	var game_round = game._round_state
	var queue:Array[int]
	queue.append(game_round.turn_order.back())
	game_round.phase_queue = queue
static func _clean_up_round(game:GameState)->bool:
	var game_round = game._round_state
	#重置行动
	game._action_state.refresh_action()
	for id in game._players:
		game.get_player(id).refresh_action()
	#增加回合数
	if game_round.current_round == RoundState.ROUND_NUMBER:
		return false
	#计算新的排序
	game_round.turn_order = game_round.pass_order.duplicate()
	#重置pass_order
	game_round.pass_order.clear()
	
	game_round.set_current_round(game_round.current_round+1)
	return true
#-------------validator-------------
static func validate_player_pass(player:PlayerState,game_round:RoundState)->bool:
	if game_round.pass_order.has(player.player_id):
		return false
	return true
#-----------executor-------------
static func apply_initialize(game:GameState)->bool:
	game._round_state.is_phase_triggered = true
	return true
	
static func apply_player_pass(player:PlayerState,game:GameState)->bool:
	var game_round = game._round_state
	var map = game._board_state
	if not validate_player_pass(player,game_round):
		return false
	#加入pass队列	
	game_round.pass_order.append(player.player_id)
	#计算pass得分
	ScoreSystem.apply_pass_score(player,map)
	#挂起助推板任务
	if game_round.current_round < RoundState.ROUND_NUMBER:
		var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.PASS,-1)
		game.push_request(player.player_id,PendingRequestFactory.create_choose_booster_pending_request(source_ctx))
	return true
static func apply_game_end(game:GameState):
	for id in game._players:
		var player = game.get_player(id)
		##资源计分
		ScoreSystem.apply_change_vp(player,ScoreSystem.calculate_remaining_resource_score(player),Enums.ScoringType.REMAINING_RESOURCE)
		##科技得分
		ScoreSystem.apply_change_vp(player,ScoreSystem.calculate_research_level_score(player),Enums.ScoringType.RESEARCH_LEVEL)
		##终局计分
		ScoreSystem.apply_change_vp(player,ScoreSystem.calculate_final_score(player,game),Enums.ScoringType.FINAL_SCORE)
