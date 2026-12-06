class_name MCTSAgent
extends AIAgent

signal think_again
const MAX_ITERATIONS = 100
const SIMULATION_DEPTH = 0
const THINK_TIME = 200

var _ai_thread:Thread
var _is_thinking:bool = false
var _cancel_think:bool = false
var dna:AIGenome

func _init(p_id:int,p_dna:AIGenome) -> void:
	dna = p_dna
	player_id = p_id
func _exit_tree() -> void:
	if _ai_thread != null and _ai_thread.is_started() and _is_thinking:
		_cancel_think = true
		
		_ai_thread.wait_to_finish()
func _start_turn():
	if _is_thinking:
		print("AI思考尚未结束")
		return
	_is_thinking = true
	_ai_thread = Thread.new()
	var snapshot = gamestate.duplicate(true)
	_ai_thread.start(start_thinking.bind(snapshot))
	
func _on_thinking_finished(cmds:Array[BaseCommand]):
	if _ai_thread.is_started():
		_ai_thread.wait_to_finish()
	
	_is_thinking = false
	for i in cmds.size():
		if i== cmds.size()-1:
			_end_turn()
		confirm_command.emit(cmds[i])
	if cmds.size() == 0:
		print("AI思考失败 ",player_id)
		think_again.emit()
		_end_turn()
func _end_turn():
	is_my_turn_active = false
func start_thinking(game:GameState):
	var cmds = think_and_get_action(game)
	if not _cancel_think:
		call_deferred("_on_thinking_finished",cmds)
func think_and_get_action(real_game_state:GameState)->Array[BaseCommand]:
	#var start_time2 = Time.get_ticks_msec()
	var root_legal_actions = ActionGenerator.get_all_valid_actions(real_game_state,player_id)
	if root_legal_actions.is_empty():
		return []
	#var end_time2 = Time.get_ticks_msec()
	#print("可行行动: ",end_time2-start_time2)
	var root = MCTSNode.new(null,null,root_legal_actions)
	var start_time = Time.get_ticks_msec()
	var iterations:int = 0
	while iterations<MAX_ITERATIONS and Time.get_ticks_msec() - start_time < THINK_TIME:
		iterations += 1
		if _cancel_think:
			return []
		#var start_time = Time.get_ticks_msec()
		var sim_state = real_game_state.duplicate(true)
		#var end_time = Time.get_ticks_msec()
		#print("拷贝: ",end_time-start_time)
		var node = root
		
		#==================选择=============
		#下一层最优的节点开始
		while node.untried_actions.is_empty() and not node.children.is_empty():
			var best_child  = node.get_best_child()
			if best_child == null or best_child.is_dead or best_child.is_end:
				break
			node = best_child
			_apply_action(sim_state,node.action_token)
			
		#=============扩展===============
		#如果还有没有试过的动作,抽一个出来
		if not node.untried_actions.is_empty():
			var action_to_try = node.untried_actions.pop_back()
			_apply_action(sim_state,action_to_try)
			
			var new_legal_actions = ActionGenerator.get_all_valid_actions(sim_state,player_id)
			var new_child = MCTSNode.new(node,action_to_try,new_legal_actions)
			node.children.append(new_child)
			new_child.check_end(sim_state,player_id)
			if new_legal_actions.is_empty() and not _is_game_over(sim_state) and not new_child.is_end:
				new_child.is_dead = true
			node = new_child
		
		if node.parent != null:
			node.parent.check_and_mark_dead()
		#=============模拟随机================
		#从这个节点开始，双方玩家瞎玩，直到深度限制
		#var current_depth = 0
		#while current_depth < SIMULATION_DEPTH and not _is_game_over(sim_state):
			#
			#var random_actions = _get_legal_actions(sim_state)
			#
			#if random_actions.is_empty():
				#break
			#
			#var random_move = random_actions.pick_random()
			#_apply_action(sim_state,random_move)
			#current_depth += 1
		
		#=========回溯===================
		#评价这条时间线，对我方有多大好处
		var score = _evaluate_dna_player_state(sim_state,player_id,dna)
		while  node != null:
			node.visits += 1.0
			node.total_score = node.total_score + score
			node = node.parent
	
	##选取一回合的所有动作
	var turn_commands:Array[BaseCommand]
	var current_node = root
	while true:
		var best_node = current_node.get_best_child(0.0)
		if best_node == null or best_node.is_dead:
			break
		var cmd = best_node.action_token
		turn_commands.append(cmd)
		if best_node.is_end:
			break
		current_node = best_node
	#for child in root.children:
		#print(child.get_message(real_game_state))
	#var end_time0 = Time.get_ticks_msec()
	#print("总用时: ",end_time0-start_time0)
	
	return turn_commands

func _evaluate_dna_player_state(game:GameState,id:int,dna:AIGenome)->float:
	var score:float = 0.0
	var player = game.get_player(id)
	var research = game._research_state
	var game_round = game._round_state
	var map = game._board_state
	var income = ResourceSystem.calculate_income(player,research,game_round)
	##游戏得分计算
	score += ScoreSystem.calculate_final_score(player,game)
	var pass_array = ScoreSystem.calculate_pass_score(player)
	for pass_score in pass_array:
		var num = ScoreSystem.calculate_player_condition(player,map,pass_score.effect_config.condition)
		score += num*pass_score.effect_config.count_value
	score += ScoreSystem.calculate_remaining_resource_score(player)
	score += ScoreSystem.calculate_research_level_score(player)
	for type in dna.income_weight:
		score += income[type]*dna.income_weight[type]*(6-game_round.current_round)
	for type in dna.resource_weight:
		score += player.get_resource_count(type) * dna.resource_weight[type]
	for type in dna.power_weight:
		score += Calculator.sumi_array(player.get_power_count_in_area(type)) * dna.power_weight[type]
	var buildings = game._board_state.get_building_on_map(id)
	for coords in buildings:
		if buildings[coords] == Enums.BuildingType.ACADEMIES_RIGHT:
			score += dna.building_weight[Enums.BuildingType.ACADEMIES_LEFT]
		else:
			score += dna.building_weight[buildings[coords]]
	for type in dna.spaceship_weight:
		if player.spaceship.has(type):
			score += dna.spaceship_weight[type]
	
	for tile in player.tech_tiles:
		if player.tech_tiles[tile]:
			for effect in ConfigLoader.get_tech_tile_config(tile).effect_config:
				if effect is ScoreEffectConfig:
					effect = effect as ScoreEffectConfig
					if effect.way == ScoreEffectConfig.GainType.PASS or effect.way == ScoreEffectConfig.GainType.EACH:
						score += dna.each_or_pass_high_tech_weight
	for action in player.actions:
		for effect in ConfigLoader.get_action_config(action).effect_config:
			if effect is ResourceGainConfig:
				effect = effect as ResourceGainConfig
				for type in effect.resource_gain:
					score += effect.resource_gain[type]* dna.income_weight[type] * (6-game_round.current_round + (1 if player.actions[action] else 0))
			if effect is ActionEnhanceConfig:
				effect = effect as ActionEnhanceConfig
				score += dna.expand_action_weight
	
	for federation in player.federations:
		if federation[1]:
			score += dna.avaliable_federation_token_weight
	
	var navi_level = research.get_tech_on_level(Enums.ResearchType.NAVIGATION,player.get_research_level(Enums.ResearchType.NAVIGATION)).get_navi_level()
	for type in player.tech_tiles:
		if player.tech_tiles[type]:
			navi_level += ConfigLoader.get_tech_tile_config(type).get_navi_level()
	var terra_level = research.get_tech_on_level(Enums.ResearchType.NAVIGATION,player.get_research_level(Enums.ResearchType.TERRAFORMING)).get_terra_level()
	score += player.get_gaia_count()*dna.gaia_count_weight
	score += (3-terra_level)*dna.terra_weight
	score += (navi_level-1) * dna.navi_weight
	
	var federation_building:Array[Vector2i] 
	for federation in map.get_federation(player.player_id):
		for pos in federation:
			if not federation_building.has(pos):
				federation_building.append(pos)
	
	for coords in buildings:
		if not federation_building.has(coords):
			score += FederationSystem.calculate_building_power(player,buildings[coords],map.get_tile_at_map(coords)) * dna.power_not_in_federation_weight
	
	
	return score/50
