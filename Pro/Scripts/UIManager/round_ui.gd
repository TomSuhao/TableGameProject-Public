class_name RoundUI
extends Control
signal booster_select(type:Enums.BoosterType)

var window_type = UIManager.WindowType.ROUND

@onready var booster: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/booster
@onready var round_socre: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/round_socre
@onready var final_score_1: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score1
@onready var final_score_2: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score2

@onready var big_building_4_4_pw: Button = $MarginContainer/Panel/MarginContainer/Container/booster/big_building4_4pw
@onready var research_lab_3_k: Button = $MarginContainer/Panel/MarginContainer/Container/booster/research_lab3_k
@onready var trading_center_2_o: Button = $MarginContainer/Panel/MarginContainer/Container/booster/trading_center2_o
@onready var miner_1_o: Button = $MarginContainer/Panel/MarginContainer/Container/booster/miner1_o
@onready var gaia_3_o: Button = $MarginContainer/Panel/MarginContainer/Container/booster/gaia3_o
@onready var deepspace_2_3c: Button = $MarginContainer/Panel/MarginContainer/Container/booster/deepspace2_3c
@onready var green_1_4c: Button = $MarginContainer/Panel/MarginContainer/Container/booster/green1_4c
@onready var type_1_o: Button = $MarginContainer/Panel/MarginContainer/Container/booster/type1_o
@onready var c_2_q: Button = $MarginContainer/Panel/MarginContainer/Container/booster/c2_q
@onready var p_2_o: Button = $MarginContainer/Panel/MarginContainer/Container/booster/p2_o
@onready var o_k: Button = $MarginContainer/Panel/MarginContainer/Container/booster/o_k
@onready var terra_1_2c: Button = $MarginContainer/Panel/MarginContainer/Container/booster/terra1_2c
@onready var fast_gaia_2_pw: Button = $MarginContainer/Panel/MarginContainer/Container/booster/fast_gaia_2pw
@onready var range_3_2_pw: Button = $MarginContainer/Panel/MarginContainer/Container/booster/range3_2pw

@onready var miner_2: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/miner_2
@onready var miner_green_3: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/miner_green_3
@onready var miner_green_4: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/miner_green_4
@onready var trading_center_3: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/trading_center_3
@onready var trading_center_4: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/trading_center_4
@onready var research_lab_4: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/research_lab_4
@onready var big_building_5: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/big_building_5
@onready var big_building_2_5: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/big_building2_5
@onready var federation_5: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/federation_5
@onready var advance_2: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/advance_2
@onready var terra_2: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/terra_2
@onready var new_type_3: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/new_type_3
@onready var new_sector_3: Button = $MarginContainer/Panel/MarginContainer/Container/round_socre/new_sector_3

@onready var sector: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/sector
@onready var pink: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/pink
@onready var green: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/green
@onready var deepspace: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/deepspace
@onready var type: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/type
@onready var satellite: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/satellite
@onready var building: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/building
@onready var building_in_federation: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/building_in_federation
@onready var big_building_distance: Button = $MarginContainer/Panel/MarginContainer/Container/final_score1/big_building_distance

@onready var booster_1: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/player_contaner/booster1
@onready var booster_2: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/player_contaner/booster2
@onready var booster_3: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/player_contaner/booster3
@onready var booster_4: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/player_contaner/booster4
@onready var booster_5: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/player_contaner/booster5
@onready var booster_6: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/player_contaner/booster6
@onready var booster_7: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/player_contaner/booster7

@onready var final_1_container: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score1/final1_container
@onready var final_2_container: VBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score2/final2_container
@onready var player_1_1: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score1/final1_container/player1
@onready var player_1_2: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score1/final1_container/player2
@onready var player_1_3: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score1/final1_container/player3
@onready var player_1_4: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score1/final1_container/player4
@onready var player_2_1: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score2/final2_container/player1
@onready var player_2_2: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score2/final2_container/player2
@onready var player_2_3: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score2/final2_container/player3
@onready var player_2_4: HBoxContainer = $MarginContainer/Panel/MarginContainer/Container/final_score2/final2_container/player4

var m_booster_array : Array[Button]
var m_round_scoring_array : Array[Button]
var m_final_scoring_array : Array[Button]
var m_player_container_array : Array[VBoxContainer]
var m_final1_player_array : Array[HBoxContainer]
var m_final2_player_array : Array[HBoxContainer]
var m_final_player_array : Array[Array]
var gamestate : GameState

var m_synchronization_dic : Dictionary
var m_player_point_dict = {}
var m_player_booster_dict = {}
func _ready() -> void:
	m_booster_array = [
		big_building_4_4_pw,
		research_lab_3_k,
		trading_center_2_o,
		miner_1_o,
		gaia_3_o,
		deepspace_2_3c,
		green_1_4c,
		type_1_o,
		c_2_q,
		p_2_o,
		o_k,
		terra_1_2c,
		fast_gaia_2_pw,
		range_3_2_pw,
	]
	m_round_scoring_array=[
		miner_2,
		miner_green_3,
		miner_green_4,
		trading_center_3,
		trading_center_4,
		research_lab_4,
		big_building_5,
		big_building_2_5,
		federation_5,
		advance_2,
		terra_2,
		new_type_3,
		new_sector_3,
	]
	m_final_scoring_array=[
		sector,
		pink,
		green,
		deepspace,
		type,
		satellite,
		building,
		building_in_federation,
		big_building_distance,
	]
	m_player_container_array = [booster_1,booster_2,booster_3,booster_4,booster_5,booster_6,booster_7]
	m_final1_player_array = [player_1_1,player_1_2,player_1_3,player_1_4]
	m_final2_player_array = [player_2_1,player_2_2,player_2_3,player_2_4]
	m_final_player_array = [m_final1_player_array,m_final2_player_array]
	
	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_round_board_update()
func on_round_board_update():
	var game_round = gamestate._round_state
	for child in booster.get_children():
		booster.remove_child(child)
	for child in round_socre.get_children():
		round_socre.remove_child(child)
	for child in final_score_1.get_children():
		final_score_1.remove_child(child)
	for child in final_score_2.get_children():
		final_score_2.remove_child(child)
	for n in m_player_container_array.size():
		for child in m_player_container_array[n].get_children():
			m_player_container_array[n].remove_child(child)
	
	##按照随机数设置
	for n in game_round._booster_random.size():
		booster.add_child(m_booster_array[game_round._booster_random[n]])
	for n in game_round._round_scoring_random.size():
		round_socre.add_child(m_round_scoring_array[game_round._round_scoring_random[n]])
	final_score_1.add_child(m_final_scoring_array[game_round._final_scoring_random[0]])
	final_score_2.add_child(m_final_scoring_array[game_round._final_scoring_random[1]])
	final_score_1.add_child(final_1_container)
	final_score_2.add_child(final_2_container)
	
	for n in m_final1_player_array.size():
		for child in m_final1_player_array[n].get_children():
			child.queue_free()
	for n in m_final2_player_array.size():
		for child in m_final2_player_array[n].get_children():
			child.queue_free()

	##设置助推板玩家状态
	var player_num = 0
	for id in gamestate._players:
		var player = gamestate.get_player(id)
		for booster_type in player.booster:
			var rect = ColorRect.new()
			rect.set_custom_minimum_size(Vector2(20,20))
			rect.set_color(player.get_faction().get_faction_color())
			m_player_container_array[game_round._booster_random.find(booster_type)].add_child(rect)
	##设置终局计分状态
		for n in 2:
			var rect = ColorRect.new()
			rect.set_custom_minimum_size(Vector2(25,25))
			rect.set_color(player.get_faction().get_faction_color())
			var label = Label.new()
			label.set_custom_minimum_size(Vector2(40,25))
			label.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
			label.set_vertical_alignment(VERTICAL_ALIGNMENT_CENTER)
			var condition = ConfigLoader.get_final_scoring_config(game_round._final_scoring_random[n]).score_condition
			label.text = str(ScoreSystem.calculate_player_condition(player,gamestate._board_state,condition))
			m_final_player_array[n][player_num].add_child(rect)
			m_final_player_array[n][player_num].add_child(label)
		player_num += 1
	##设置回合状态
	for round_scoring in m_round_scoring_array:
		round_scoring.disabled = false
	for n in game_round.current_round-1:
		m_round_scoring_array[game_round._round_scoring_random[n]].disabled = true
	
	
func random_set(dict:Dictionary):
	var random_booster = dict["random_booster"]
	var random_round_scoring = dict["random_round_scoring"]
	var random_final_scoring = dict["random_final_scoring"]
	
	for n in m_booster_array.size():
		booster.remove_child(m_booster_array[n])
	for n in m_round_scoring_array.size():
		round_socre.remove_child(m_round_scoring_array[n])
	for n in m_final_scoring_array.size():
		final_score_1.remove_child(m_final_scoring_array[n])
		
	for n in 7:
		booster.add_child(m_booster_array[random_booster[n]])
	for n in 6:
		round_socre.add_child(m_round_scoring_array[random_round_scoring[n]])
	final_score_1.add_child(m_final_scoring_array[random_final_scoring[0]])
	final_score_2.add_child(m_final_scoring_array[random_final_scoring[1]])


func set_booster_disabled(disabled:bool):
	if disabled:
		for child in booster.get_children():
			child.set_disabled(disabled)
	else:
		for child in booster.get_children():
			child.set_disabled(disabled)
		for id in m_player_booster_dict:
			m_player_booster_dict[id].set_disabled(true)

func _on_big_building_4_4_pw_button_down() -> void:
	booster_select.emit(Enums.BoosterType.BIG_BUILDING4_4PW)
	pass # Replace with function body.


func _on_research_lab_3_k_button_down() -> void:
	booster_select.emit(Enums.BoosterType.RESEARCH_LAB3_K)
	pass # Replace with function body.


func _on_trading_center_2_o_button_down() -> void:
	booster_select.emit(Enums.BoosterType.TRADING_CENTER2_O)
	pass # Replace with function body.


func _on_miner_1_o_button_down() -> void:
	booster_select.emit(Enums.BoosterType.MINER1_O)
	pass # Replace with function body.


func _on_gaia_3_o_button_down() -> void:
	booster_select.emit(Enums.BoosterType.GAIA3_O)
	pass # Replace with function body.


func _on_deepspace_2_3c_button_down() -> void:
	booster_select.emit(Enums.BoosterType.DEEPSPACE2_3C)
	pass # Replace with function body.


func _on_green_1_4c_button_down() -> void:
	booster_select.emit(Enums.BoosterType.GREEN1_4C)
	pass # Replace with function body.


func _on_type_1_o_button_down() -> void:
	booster_select.emit(Enums.BoosterType.TYPE1_O)
	pass # Replace with function body.


func _on_c_2_q_button_down() -> void:
	booster_select.emit(Enums.BoosterType.C2_Q)
	pass # Replace with function body.


func _on_p_2_o_button_down() -> void:
	booster_select.emit(Enums.BoosterType.P2_O)
	pass # Replace with function body.


func _on_o_k_button_down() -> void:
	booster_select.emit(Enums.BoosterType.O_K)
	pass # Replace with function body.


func _on_terra_1_2c_button_down() -> void:
	booster_select.emit(Enums.BoosterType.TERRA1_2C)
	pass # Replace with function body.


func _on_fast_gaia_2_pw_button_down() -> void:
	booster_select.emit(Enums.BoosterType.FAST_GAIA_2PW)
	pass # Replace with function body.


func _on_range_3_2_pw_button_down() -> void:
	booster_select.emit(Enums.BoosterType.RANGE3_2PW)
	pass # Replace with function body.


func _on_button_close_button_down() -> void:
	self.hide()
