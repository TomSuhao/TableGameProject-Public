class_name AIAgent
extends PlayerAgent

const RESOURCE_RATE:Array = [1.89,1.34,0.96,0.69,0.49,0.35,0]
const INCOME_RATE:Array = [5.72,3.83,2.49,1.53,0.84,0.35,0]

static func _get_legal_actions(game:GameState,decision_id:int = -1)->Dictionary:
	var current_player_id = game.get_current_player_id()
	##首先判断当前游戏回合需要行动的玩家行动
	if current_player_id != -1 and not game._round_state.is_phase_triggered:
		return {
			"id":current_player_id,
			"cmds":ActionGenerator.get_all_valid_actions(game,current_player_id),
		}
	##其次判断本玩家发起玩家的行动
	if decision_id != -1:
		var cmds = ActionGenerator.get_all_valid_actions(game,decision_id)
		if not  cmds.is_empty():
			return {
				"id":decision_id,
				"cmds":cmds
			}
	##最后判断其他玩家的挂起任务
	if not game.is_pending_requests_empty():
		for id in game._players:
			var request = game.peek_request(id)
			if not  request.is_empty():
				current_player_id = id
				break
					
	var valid_actions = ActionGenerator.get_all_valid_actions(game,current_player_id)
	return {
		"id":current_player_id,
		"cmds":valid_actions,
	}
static func _apply_action(game:GameState,cmd:BaseCommand):
	cmd.execute(game)
	PhaseSystem.check_and_advance_phase(game)
static func _is_game_over(game:GameState)->bool:
	return game.current_game_phase == GameState.GamePhaseType.GAME_END
##给当前局势计算一个局势分
func _evaluate_state(game:GameState)->Dictionary[int,float]:
	var scoreboard:Dictionary[int,float]
	for p in game._players:
		scoreboard[p] = _evaluate_player_state(game,p)
	return scoreboard

func _evaluate_player_state(game:GameState,id:int)->float:
	var score = 0.0
	var player = game.get_player(id)
	var research = game._research_state
	var resource_rate =  RESOURCE_RATE[game._round_state.current_round]
	var income_rate = INCOME_RATE[game._round_state.current_round]
	score += player.get_resource_count(Enums.ResourceType.VP)*1
	score += calculate_building_score(game,game._board_state.get_building_on_map(id))*income_rate
	score += calculate_research_score(game,player)*4*income_rate
	score += calculate_income_score(game,player)*income_rate
	score += ScoreSystem.calculate_research_level_score(player)
	score += ScoreSystem.calculate_final_score(player,game)
	score += ScoreSystem.calculate_remaining_resource_score(player)
	score += player.get_resource_count(Enums.ResourceType.CREDITS)*0.5* resource_rate
	score += player.get_resource_count(Enums.ResourceType.ORE)*1.5*resource_rate
	score += player.get_resource_count(Enums.ResourceType.KNOWLEDGE)*1*resource_rate
	score += player.get_resource_count(Enums.ResourceType.QIC)*3*resource_rate
	score += player.get_power_count()*0.3*resource_rate
	score += Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER_GAIA)) *0.3*resource_rate
	score += Calculator.sumi_array(player.get_power_count_in_area(Enums.PowerArea.POWER3))*0.7*resource_rate
	score += player.spaceship.size()*15*resource_rate
	var navi_level = research.get_tech_on_level(Enums.ResearchType.NAVIGATION,player.get_research_level(Enums.ResearchType.NAVIGATION)).get_navi_level()
	for type in player.tech_tiles:
		if player.tech_tiles[type]:
			navi_level += ConfigLoader.get_tech_tile_config(type).get_navi_level()
	var terra_level = research.get_tech_on_level(Enums.ResearchType.NAVIGATION,player.get_research_level(Enums.ResearchType.TERRAFORMING)).get_terra_level()
	score += player.get_gaia_count()*8*resource_rate
	score += (navi_level-1)*15*resource_rate if navi_level==2 else (navi_level-1)*8*resource_rate
	score += resource_rate*8*(3-terra_level)
	return score/70
func calculate_building_score(game:GameState,buildings:Dictionary[Vector2i,Enums.BuildingType] )->float:
	var count:float= 0
	for coords in buildings:
		var buildng = buildings[coords]
		match buildng:
			Enums.BuildingType.GAIAFORMER:
				count += 5
			Enums.BuildingType.MINER:
				count += 7
			Enums.BuildingType.TRADING_CENTER:
				count += 14
			Enums.BuildingType.RESEARCH_LAB:
				count += 28
			Enums.BuildingType.ACADEMIES_LEFT:
				count += 52
			Enums.BuildingType.ACADEMIES_RIGHT:
				count+= 52
			Enums.BuildingType.PLANETARY_INSTITUE:
				count+= 32
			Enums.BuildingType.LOSTMINER:
				count += 5
	return count
func calculate_research_score(game:GameState,player:PlayerState)->float:
	var count = 0
	for type in player.research_level:
		count += player.research_level[type]
	return count
func calculate_income_score(game:GameState,player:PlayerState)->float:
	var income = ResourceSystem.calculate_income(player,game._research_state,game._round_state)
	var income_score:float = 0.0
	for ic in income:
		var value = income[ic]
		match ic:
			Enums.IncomeType.GAIN_CREDITS:
				income_score += value*0.5
			Enums.IncomeType.GAIN_ORE:
				income_score +=  3*value
			Enums.IncomeType.GAIN_KNOWLEDGE:
				income_score += value*2
			Enums.IncomeType.GAIN_QIC:
				income_score += value*4
			Enums.IncomeType.CHARGE_POWER:
				income_score += value*0.5
			Enums.IncomeType.GAIN_POWER3:
				income_score += value*1
			Enums.IncomeType.GAIN_POWER1:
				income_score += value*0.5
	return income_score
