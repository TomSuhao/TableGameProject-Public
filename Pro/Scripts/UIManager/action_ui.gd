class_name ActionUI
extends Control

signal take_action(type:Enums.ActionType)
signal take_artifact(type:Enums.ArtifactType)
signal choose_federation(type:Enums.FederationType)
signal tech_tile_select(type:Enums.TechTileType)

const FOLD:Texture2D = preload("res://Assets/Images/行动/fold.png")
var window_type =UIManager.WindowType.ACTION

@onready var button_3k_7pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action/Button_3k7pw
@onready var button_2terra_5pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action/Button_2terra5pw
@onready var button_2o_4pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action/Button_2o4pw
@onready var button_7c_4pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action/Button_7c4pw
@onready var button_2k_4pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action/Button_2k4pw
@onready var button_1terra_3pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action/Button_1terra3pw
@onready var button_2p_3pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action/Button_2p3pw

@onready var button_tile_2q: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship1/Button_tile_2q
@onready var button_gaia_2_pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship1/Button_gaia_2pw
@onready var button_1_terra_3c: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship1/Button_1terra_3c
@onready var button_type_2q: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship2/Button_type_2q
@onready var button_advance_3_pw_2k: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship2/Button_advance_3pw2k
@onready var button_pink_6c: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship2/Button_pink_6c
@onready var button_gain_tech_3q: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship3/Button_gain_tech_3q
@onready var button_tc_3_pw_1o: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship3/Button_tc_3pw1o
@onready var button_2c_1q_2k: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship3/Button_2c1q_2k
@onready var button_score_federation_3q: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4/Button_score_federation_3q
@onready var button_rl_3_pw_2o: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4/Button_rl_3pw2o
@onready var button_3_range_1k: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4/Button_3range_1k

@onready var button_o_3k: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship1/Button_o3k
@onready var button_navi_1: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship2/Button_navi1
@onready var button_terra_2_m: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship3/Button_terra2_m

@onready var spaceship_1: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship1
@onready var spaceship_2: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship2
@onready var spaceship_3: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship3
@onready var spaceship_4: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4
@onready var public_action_area: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Public_action


@onready var player_1: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship1/player1
@onready var player_2: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship2/player2
@onready var player_3: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship3/player3
@onready var player_4: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4/player4

@onready var artifact_1: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4/Artifact1
@onready var artifact_2: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4/Artifact2
@onready var artifact_3: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/Artifact3
@onready var artifact_4: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/Artifact4

@onready var federation_1: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship1/federation1
@onready var federation_2: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship2/federation2
@onready var federation_3: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship3/federation3
@onready var federation_4: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Spaceship4/federation4

@onready var other_action_left: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Personal_action/other_action_left
@onready var player_action_middle: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Personal_action/player_action
@onready var other_action_right: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Personal_action/other_action_right

@onready var fede_1: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/fede1
@onready var fede_2: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/fede2
@onready var fede_3: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/fede3
@onready var fede_4: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/fede4
@onready var fede_5: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/fede5
@onready var fede_6: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Aritfacts/fede6


var m_action_array: Array[Button]
var m_spaceship_action_array : Array[Button]
var m_artifact_array:Array[Button]

var m_player_container_array :Array[VBoxContainer]
var m_spaceship_federation_array:Array[Button]
var m_federation_array : Array[Button]
var m_charge_num = [0,2,2,3]

var m_tech_tile_arry:Array[Button]
var m_spaceship_array:Array[HBoxContainer]

var m_booster_action_dict = {}
var m_building_action_dict = {}
var m_tech_action_dict = {}

var m_is_spaceship_window_type = false

var m_action_fold_array  : Array[ColorRect]
var gamestate:GameState

func _ready() -> void:
	m_action_array=[
		button_3k_7pw,
		button_2terra_5pw,
		button_2o_4pw,
		button_7c_4pw,
		button_2k_4pw,
		button_1terra_3pw,
		button_2p_3pw
	]
	m_spaceship_action_array=[
		button_tile_2q,
		button_gaia_2_pw,
		button_1_terra_3c,
		button_type_2q,
		button_advance_3_pw_2k,
		button_pink_6c,
		button_gain_tech_3q,
		button_tc_3_pw_1o,
		button_2c_1q_2k,
		button_score_federation_3q,
		button_rl_3_pw_2o,
		button_3_range_1k,		
	]
	m_tech_tile_arry=[button_o_3k,button_navi_1,button_terra_2_m]
	m_player_container_array = [player_1,player_2,player_3,player_4]
	m_spaceship_array = [spaceship_1,spaceship_2,spaceship_3,spaceship_4]
	m_artifact_array = [artifact_1,artifact_2,artifact_3,artifact_4]
	m_spaceship_federation_array = [federation_1,federation_2,federation_3,federation_4,]
	m_federation_array = [fede_1,fede_2,fede_3,fede_4,fede_5,fede_6,]
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_action_board_update()
func on_action_board_update():
	var action = gamestate._action_state
	##公共行动,舰队行动
	for type in action.actions:
		if ConfigLoader.get_action_config(type).action_area == Enums.ActionArea.PUBLIC:
			for child in m_action_array[type].get_children():
				child.queue_free()
			if not action.actions[type]:
				var rect = TextureRect.new()
				rect.texture = FOLD
				m_action_array[type].add_child(rect)
				rect.custom_minimum_size = Vector2(70,60)
				rect.grow_horizontal = Control.GROW_DIRECTION_BOTH
				rect.grow_vertical = Control.GROW_DIRECTION_BEGIN
				rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		if ConfigLoader.get_action_config(type).action_area == Enums.ActionArea.SPACESHIP:
			for child in m_spaceship_action_array[type-7].get_children():
				child.queue_free()
			if not action.actions[type]:
				var rect = TextureRect.new()
				rect.texture = FOLD
				rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				rect.grow_horizontal = Control.GROW_DIRECTION_BOTH
				rect.grow_vertical = Control.GROW_DIRECTION_BEGIN
				m_spaceship_action_array[type-7].add_child(rect)
				rect.custom_minimum_size = Vector2(70,60)
				rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	##圣物
	for n in action.artifacts.size():
		var artifact_type = action._artifact_random[n]
		m_artifact_array[n].text = ConfigLoader.get_artifact_config(artifact_type).name
		m_artifact_array[n].text = ""
		if action.artifacts[artifact_type]:
			m_artifact_array[n].icon = ConfigLoader.get_artifact_config(artifact_type).icon
		for connection in m_artifact_array[n].button_down.get_connections():
			m_artifact_array[n].button_down.disconnect(connection.callable)
		m_artifact_array[n].button_down.connect(func():take_artifact.emit(artifact_type))
		m_artifact_array[n].visible =  action.artifacts[artifact_type]
	
	var research = gamestate._research_state
	##舰队科技版
	for n in m_tech_tile_arry.size():
		var tile_type = research._spaceship_random[n]
		for connection in m_tech_tile_arry[n].button_down.get_connections():
			m_tech_tile_arry[n].button_down.disconnect(connection.callable)
		m_tech_tile_arry[n].icon = ConfigLoader.get_tech_tile_config(tile_type).icon
		m_tech_tile_arry[n].button_down.connect(func():tech_tile_select.emit(tile_type))
	##公共城邦
	for n in m_federation_array.size():
		var fede_type = Enums.FederationType.values()[n]
		for connection in m_federation_array[n].button_down.get_connections():
			m_federation_array[n].button_down.disconnect(connection.callable)
		m_federation_array[n].icon = ConfigLoader.get_federation_config(fede_type).icon
		m_federation_array[n].text = str(research.federations[fede_type])
		m_federation_array[n].button_down.connect(func():choose_federation.emit(fede_type))
		m_federation_array[n].visible =  (research.federations[fede_type]!=0)
	##舰队城邦
	for n in m_spaceship_federation_array.size():
		var fede_type = research._spaceship_federation_random[n]
		for connection in m_spaceship_federation_array[n].button_down.get_connections():
			m_spaceship_federation_array[n].button_down.disconnect(connection.callable)
		m_spaceship_federation_array[n].icon = ConfigLoader.get_federation_config(fede_type).icon
		m_spaceship_federation_array[n].button_down.connect(func():choose_federation.emit(fede_type))
		m_spaceship_federation_array[n].visible =  (research.federations[fede_type]==1)
	##玩家进入舰队情况
	for container in m_player_container_array:
		for child in container.get_children():
			child.queue_free()
	for spaceship in action.spaceship_player:
		for player_id in action.spaceship_player[spaceship]:
			var rect = ColorRect.new()
			rect.set_custom_minimum_size(Vector2(20,20))
			rect.set_color(gamestate.get_player(player_id).get_faction().get_faction_color())
			m_player_container_array[spaceship].add_child(rect)
	##玩家行动
	for child in player_action_middle.get_children():
		child.queue_free()
	for child in other_action_left.get_children():
		child.queue_free()
	for child in other_action_right.get_children():
		child.queue_free()
	
	var left = true
	for id in gamestate._players:
		if id == SessionData.player_id:
			continue
		var player = gamestate.get_player(id)
		for type in player.actions:
			var player_action = Button.new()
			player_action.icon = ConfigLoader.get_action_config(type).icon
			player_action.expand_icon = true
			player_action.set_custom_minimum_size(Vector2(60,60))
			if left:
				other_action_left.add_child(player_action)
			else:
				other_action_right.add_child(player_action)
			if !player.actions[type]:
				var rect = TextureRect.new()
				rect.texture = FOLD
				player_action.add_child(rect)
				rect.custom_minimum_size = Vector2(60,50)
				rect.grow_horizontal = Control.GROW_DIRECTION_BOTH
				rect.grow_vertical = Control.GROW_DIRECTION_BOTH
				rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				
			var color_rect = ColorRect.new()
			color_rect.modulate = player.get_faction().get_faction_color()
			color_rect.custom_minimum_size = Vector2(60,10)
			player_action.add_child(color_rect)
			color_rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
			color_rect.grow_horizontal = Control.GROW_DIRECTION_BOTH
			color_rect.grow_vertical = Control.GROW_DIRECTION_BEGIN
		left = !left
	if SessionData.player_id == -1:
		return
	for type in gamestate.get_player(SessionData.player_id).actions:
		var player_action = Button.new()
		player_action.icon = ConfigLoader.get_action_config(type).icon
		player_action.expand_icon = true
		player_action.set_custom_minimum_size(Vector2(100,100))
		player_action_middle.add_child(player_action)
		player_action.button_down.connect(func():take_action.emit(type))
		if !gamestate.get_player(SessionData.player_id).actions[type]:
			var rect = TextureRect.new()
			rect.texture = FOLD
			player_action.add_child(rect)
			rect.custom_minimum_size = Vector2(100,90)
			rect.grow_horizontal = Control.GROW_DIRECTION_BOTH
			rect.grow_vertical = Control.GROW_DIRECTION_BOTH
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	
func set_all_action_disabled(disabled):
	pass
	#if !disabled:
		#for n in m_action_array.size():
			#if m_action_isused_array[n]:
				#m_action_array[n].set_disabled(true)
			#else:
				#m_action_array[n].set_disabled(false)
		#
		#for n in m_spaceship_action_array.size():
			#if m_spaceship_action_isused_array[n]||!m_spaceship_is_enter_array[get_spaceship_for_action(n)]:
				#m_spaceship_action_array[n].set_disabled(true)
			#else:
				#m_spaceship_action_array[n].set_disabled(false)
		#for action in m_personal_dict:
			#if !m_personal_dict[action]:
				#action.set_disabled(false)
	#else:
		#for button in m_action_array:
			#button.set_disabled(true)
		#for button in m_spaceship_action_array:
			#button.set_disabled(true)
		#for button in personal_action.get_children():
			#button.set_disabled(true)



func _on_button_3k_7_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.K3_7PW)
	pass # Replace with function body.


func _on_button_2_terra_5_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.TERRA2_5PW)
	pass # Replace with function body.


func _on_button_2o_4_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.O2_4PW)
	pass # Replace with function body.


func _on_button_7c_4_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.C7_4PW)
	pass # Replace with function body.


func _on_button_2k_4_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.K2_4PW)
	pass # Replace with function body.


func _on_button_1_terra_3_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.TERRA1_3PW)
	pass # Replace with function body.


func _on_button_2p_3_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.P2_3PW)
	pass # Replace with function body.

func _on_button_tile_2q_button_down() -> void:
	take_action.emit(Enums.ActionType.TILE_SCORE_2Q)
	pass # Replace with function body.


func _on_button_gaia_2_pw_button_down() -> void:
	take_action.emit(Enums.ActionType.FAST_GAIA_2PW)
	pass # Replace with function body.


func _on_button_1_terra_3c_button_down() -> void:
	take_action.emit(Enums.ActionType.TERRA1_3C)
	pass # Replace with function body.


func _on_button_type_2q_button_down() -> void:
	take_action.emit(Enums.ActionType.TYPE_SCORE_2Q)
	pass # Replace with function body.


func _on_button_advance_3_pw_2k_button_down() -> void:
	take_action.emit(Enums.ActionType.ADVANCE_3PW2K)
	pass # Replace with function body.


func _on_button_pink_6c_button_down() -> void:
	take_action.emit(Enums.ActionType.PINK_MINER_6C)
	pass # Replace with function body.


func _on_button_gain_tech_3q_button_down() -> void:
	take_action.emit(Enums.ActionType.GAIN_TECH_TILE_3Q)
	pass # Replace with function body.


func _on_button_tc_3_pw_1o_button_down() -> void:
	take_action.emit(Enums.ActionType.TRADING_CENTER_3PW1O)
	pass # Replace with function body.


func _on_button_2c_1q_2k_button_down() -> void:
	take_action.emit(Enums.ActionType.C2Q_2K)
	pass # Replace with function body.


func _on_button_score_federation_3q_button_down() -> void:
	take_action.emit(Enums.ActionType.SCORE_FEDERATION_3Q)
	pass # Replace with function body.


func _on_button_rl_3_pw_2o_button_down() -> void:
	take_action.emit(Enums.ActionType.RESEARCH_LAB_3PW2O)
	pass # Replace with function body.


func _on_button_3_range_1k_button_down() -> void:
	take_action.emit(Enums.ActionType.RANGE3_1K)
	pass # Replace with function body.


func _on_button_close_button_down() -> void:
	self.hide()
