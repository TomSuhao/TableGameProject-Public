class_name SandboxTrainer
extends Node

const GENERATIONS = 150
const POPULATION_SIZE = 20

var faction_populations:Dictionary[Enums.FactionType,Array]

func _ready() -> void:
	for type in Enums.FactionType.values():
		if type == Enums.FactionType.NONE:
			continue
		faction_populations[type] = []
		for i in POPULATION_SIZE:
			faction_populations[type].append(AIGenome.create_random())
	
	_run_evolution.call_deferred()

func _run_evolution():
	for gen in GENERATIONS:
		print("------正在测试第 %d 代-----" %gen)
		
		var faction_scoreboard:Dictionary[Enums.FactionType,Dictionary]
		for type in faction_populations:
			var scoreboard:Dictionary[AIGenome,int]
			for dna in faction_populations[type]:
				scoreboard[dna] = 0
			faction_scoreboard[type] = scoreboard
			
			faction_populations[type].shuffle()
			
		for i in POPULATION_SIZE:
			var dna_p1 = faction_populations[Enums.FactionType.XENOS][i]
			var dna_p2 = faction_populations[Enums.FactionType.AMBAS][i]
			var dna_p3 = faction_populations[Enums.FactionType.TERRANS][i]
			var dna_p4 = faction_populations[Enums.FactionType.HADSCH_HALLAS][i]
			
			var final_state = _play_match(dna_p1,dna_p2,dna_p3,dna_p4)
			faction_scoreboard[Enums.FactionType.XENOS][dna_p1] = final_state.get_player(0).get_resource_count(Enums.ResourceType.VP)
			faction_scoreboard[Enums.FactionType.AMBAS][dna_p2] = final_state.get_player(1).get_resource_count(Enums.ResourceType.VP)
			faction_scoreboard[Enums.FactionType.TERRANS][dna_p3] = final_state.get_player(2).get_resource_count(Enums.ResourceType.VP)
			faction_scoreboard[Enums.FactionType.HADSCH_HALLAS][dna_p4] = final_state.get_player(3).get_resource_count(Enums.ResourceType.VP)
			print("测试轮次 ",i," 本次得分 %d 和 %d %d 和 %d %d 和 %d %d 和 %d" %[final_state.get_player(0).get_resource_count(Enums.ResourceType.VP),MapSystem.calculate_player_building_count(final_state.get_player(0),final_state._board_state),
				final_state.get_player(1).get_resource_count(Enums.ResourceType.VP),MapSystem.calculate_player_building_count(final_state.get_player(1),final_state._board_state),
				final_state.get_player(2).get_resource_count(Enums.ResourceType.VP),MapSystem.calculate_player_building_count(final_state.get_player(2),final_state._board_state),
				final_state.get_player(3).get_resource_count(Enums.ResourceType.VP),MapSystem.calculate_player_building_count(final_state.get_player(3),final_state._board_state)
				])
			
		var best_faction_dna:Dictionary[Enums.FactionType,AIGenome]
		for type in faction_populations:
			faction_populations[type].sort_custom(func(a,b):return faction_scoreboard[type][a] >faction_scoreboard[type][b])
			best_faction_dna[type] = faction_populations[type][0]
			print("第 %d 代最高得分 %d " %[gen,faction_scoreboard[type][best_faction_dna[type]]],Enums.FactionType.keys()[type])
			var populations = faction_populations[type] as Array[AIGenome]
			faction_populations[type] = _breed_next_generation(populations)
		
		await get_tree().process_frame
		save_train_data(faction_populations)
	
	return
		

func _play_match(dna1:AIGenome,dna2:AIGenome,dna3:AIGenome,dna4:AIGenome)->GameState:
	## 0-1号玩家分别是 异空，大使，人类，火鸡
	var game:GameState = _load_fix_game()
	
	var agent1 = MCTSAgent.new(0,dna1)
	var agent2 = MCTSAgent.new(1,dna2)
	var agent3 = MCTSAgent.new(2,dna3)
	var agent4 = MCTSAgent.new(3,dna4)
	
	var turn_limit = 5000
	var current_turn = 0
	
	##循环直到游戏结束
	while not AIAgent._is_game_over(game) and current_turn <turn_limit:
		
		var cmd1 = agent1.think_and_get_action(game)
		if not cmd1.is_empty():
			#print("异空AI思考轮次 ",current_turn)
			for cmd in cmd1:
				AIAgent._apply_action(game,cmd)
		var cmd2 = agent2.think_and_get_action(game)
		if not cmd2.is_empty():
			#print("大使AI思考轮次 ",current_turn)
			for cmd in cmd2:
				AIAgent._apply_action(game,cmd)
		var cmd3 = agent3.think_and_get_action(game)
		if not cmd3.is_empty():
			#print("人类AI思考轮次 ",current_turn)
			for cmd in cmd3:
				AIAgent._apply_action(game,cmd)
		var cmd4 = agent4.think_and_get_action(game)
		if not cmd4.is_empty():
			#print("火鸡AI思考轮次 ",current_turn)
			for cmd in cmd4:
				AIAgent._apply_action(game,cmd)
		
		
		
		current_turn += 1
	
	return game

func _breed_next_generation(sorted_parents:Array)->Array[AIGenome]:
	var next_gen:Array[AIGenome]
	
	for i in POPULATION_SIZE*0.2:
		next_gen.append(sorted_parents[i])
	
	while next_gen.size()<POPULATION_SIZE:
		var p1 = sorted_parents[randi() % (POPULATION_SIZE/2)]
		var p2 = sorted_parents[randi() % (POPULATION_SIZE/2)]
		
		var child = AIGenome.crossover(p1,p2)
		child.mutate()
		next_gen.append(child)
	
	return next_gen

func _load_fix_game()->GameState:
	var game:GameState = GameState.new()
	var save_data = SaveManager.load_game("AITEST",SaveManager.SaveMode.SAVE)
	game.from_dict(save_data["latest_state"])
	return game
func save_train_data(data:Dictionary):
	var save_path = "user://Pro/Save/AITrain.ai"
	var save_data:Dictionary
	for type in data:
		var array:Array
		for dna in data[type]:
			dna = dna as AIGenome
			array.append(dna.to_dict())
		save_data[type] = array
	var file = FileAccess.open(save_path,FileAccess.WRITE)
	if file == null:
		return
	
	file.store_string(var_to_str(save_data))
	file.close()
