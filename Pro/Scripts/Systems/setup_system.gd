class_name SetupSystem

#============核心函数========
static func apply_setup_game_online(peer_to_player:Dictionary[int,int])->GameState:
	randomize()
	var game = GameState.new()
	var map = game._board_state
	var research = game._research_state
	var action = game._action_state
	var game_round = game._round_state
	game._game_id = generate_uuid_v4()
	#随机设置地图
	map._random_set()
	map.set_map_board()
	#随机设置科技板
	research._random_set()
	research.set_research_board()
	research.set_auxiliary()
	#随机设置行动板
	action._random_set()
	action.set_action_board()
	action.set_auxiliary()
	#科技城和城邦蛋不能同时出现
	federation_and_artifact(action,research)
	#加入玩家
	for i in 4:
		var player = PlayerState.new()
		player.player_id = i
		game._players[player.player_id] = player
		game_round.turn_order.append(player.player_id)
	
	#for peer in peer_to_player:
		#var id = peer_to_player[peer]
		#if id == -1:
			#continue
		#var player = PlayerState.new()
		#player.player_id = id
		#game._players[player.player_id] = player
		#game_round.turn_order.append(player.player_id)
	#随机设置回合面板
	game_round._random_set()
	game_round.set_scoring()
	game_round.set_booster(game._players.size())
	game_round.turn_order.shuffle()
	return game
static func apply_setup_game_local(player_num:int)->GameState:
	randomize()
	var game = GameState.new()
	var map = game._board_state
	var research = game._research_state
	var action = game._action_state
	var game_round = game._round_state
	
	#随机设置地图
	map._random_set()
	map.set_map_board()
	#随机设置科技板
	research._random_set()
	research.set_research_board()
	research.set_auxiliary()
	#随机设置行动板
	action._random_set()
	action.set_action_board()
	action.set_auxiliary()
	
	federation_and_artifact(action,research)
	
	#加入玩家
	
	for i in player_num:
		var player = PlayerState.new()
		player.player_id = i
		game._players[player.player_id] = player
		game_round.turn_order.append(player.player_id)
	#随机设置回合面板
	game_round._random_set()
	game_round.set_scoring()
	game_round.set_booster(game._players.size())
	game_round.turn_order.shuffle()
	return game
static func apply_setup_game_from_data(path:String)->GameState:
	var game = ResourceLoader.load(path)
	game = game as GameState
	
	game._research_state.set_auxiliary()
	game._action_state.set_auxiliary()
	return game

# 生成标准的 UUID v4 字符串
static func generate_uuid_v4() -> String:
	var b = []
	for i in range(16):
		b.append(randi() % 256)
	
	# UUID v4 规范要求修改特定的位
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	
	return "%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x" % [
		b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7],
		b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]
		]
static func federation_and_artifact(action:ActionState,research:ResearchState):
	while action._artifact_random.has(Enums.ArtifactType.SCORE_FEDERATION) and research._spaceship_federation_random.has(Enums.FederationType.GAIN_TECH_TILE):
		action.artifacts.clear()
		action._init_randoms()
		action._random_set()
		action.set_artifacts()
		#print("触发")
