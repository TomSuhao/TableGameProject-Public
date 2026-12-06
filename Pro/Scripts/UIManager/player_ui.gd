class_name PlayerUI
extends Control

signal select_tech_tile(type:Enums.TechTileType)
signal select_federation(type:Enums.FederationType)
signal action_activate(type:Enums.ActionType)

const GAIA_BOARD:Texture2D = preload("res://Assets/Images/种族盖亚机/0.png")
const GAIA:Texture2D = preload("res://Assets/Images/建筑/5.png")
const GAIA_DESTROY:Texture2D = preload("res://Assets/Images/tile.png")

@onready var c: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/resource/C
@onready var o: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/resource/O
@onready var k: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/resource/K
@onready var q: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/resource/Q
@onready var p_3: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/power/P3
@onready var p_2: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/power/P2
@onready var p_1: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/power/P1
@onready var pw: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/power/PW
@onready var pg: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row2/VBoxContainer/PG
@onready var vp: Label = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row2/VBoxContainer/VP
@onready var vp_gain: TextureButton = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row2/VBoxContainer/VP/VPGain
@onready var power_charge: TextureButton = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row1/power/PW/PowerCharge

@onready var tech_panel: HBoxContainer = $MarginContainer/Player1/tech_panel
@onready var building_panel: Panel = $MarginContainer/Player1/player_panel/building_panel

@export var tech_tile_1: HBoxContainer 
@export var tech_tile_2: HBoxContainer 
@export var tech_tile_3: HBoxContainer

@export var booster: Button 
@export var booster_fold: TextureRect
@export var faction_action: Button
@export var faction_fold: TextureRect
@export var faction_terra: HBoxContainer

@export var artifacts: VBoxContainer
@export var federations: HBoxContainer

@onready var player: Button = $MarginContainer/Player1/player_panel/resource_panel/VBoxContainer/row2/Player

@onready var miner: TextureRect = $MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/miner/miner
@onready var miner_container: HBoxContainer = $MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/miner/miner/miner_container
@onready var trading_center: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/2power/trading_center"
@onready var trading_center_container: HBoxContainer = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/2power/trading_center/trading_center_container"
@onready var research_lab: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/2power/research_lab"
@onready var research_lab_container: HBoxContainer = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/2power/research_lab/research_lab_container"
@onready var planetary_institue: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/planetary_institue"
@onready var planetary_container: Button = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/planetary_institue/planetary_container"
@onready var academies: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/academies"
@onready var academies_container: HBoxContainer = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/academies/academies_container"
@onready var gaia_container: VBoxContainer = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/gaia/gaia_container"
@onready var gaia: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/gaia"
@onready var ac_fold: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/academies/academies_container/Button2/ac_fold"
@onready var sh_fold: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/planetary_institue/planetary_container/sh_fold"
@onready var special_action: TextureRect = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power/planetary_institue/special_action"

@onready var _3_power: HBoxContainer = $"MarginContainer/Player1/player_panel/building_panel/MarginContainer/VBoxContainer/3power"

var m_miner_array : Array[Control]
var m_trading_center_array : Array[Control]
var m_research_lab_array : Array[Control]
var m_academines_array : Array[Control]
var m_planetry_institute_array : Array[Control]
var m_gaia_array : Array[Control]
var m_action_fold_array : Array[ColorRect]
var m_power_area:Dictionary[Enums.PowerArea,Label]
var gamestate:GameState
var m_id:int = -1
var is_flashing: bool
var tween:Tween
var is_local_player:bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	
	m_power_area[Enums.PowerArea.POWER1] = p_1
	m_power_area[Enums.PowerArea.POWER2] = p_2
	m_power_area[Enums.PowerArea.POWER3] = p_3
	m_power_area[Enums.PowerArea.POWER_GAIA] = pg
	MultiplayerManager.player_network_change.connect(_on_player_network_change)
	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	update_player_UI()
func _on_player_network_change():
	if m_id != -1:
		update_player_information_UI()
func update_player_UI():
	if m_id == -1:
		return
	update_resource_UI()
	update_building_UI()
	update_tech_tile_UI()
	update_artifact_UI()
	update_federation_UI()
	update_booster_UI()
	update_player_information_UI()
func update_resource_UI():
	
	var resource = gamestate._players[m_id].resources
	var power = gamestate._players[m_id].powers
	var income = ResourceSystem.calculate_income(gamestate._players[m_id],gamestate._research_state,gamestate._round_state)
	for area in m_power_area:
		for child in m_power_area[area].get_children():
			if child is ColorRect:
				child.queue_free()
				m_power_area[area].remove_child(child)
	c.text = "   :  " + str(resource[Enums.ResourceType.CREDITS]) + " +" + str(income[Enums.IncomeType.GAIN_CREDITS])
	o.text = "   :  " + str(resource[Enums.ResourceType.ORE]) + " +" + str(income[Enums.IncomeType.GAIN_ORE]) 
	k.text = "   :  " + str(resource[Enums.ResourceType.KNOWLEDGE]) + " +" + str(income[Enums.IncomeType.GAIN_KNOWLEDGE]) 
	q.text = "   :  " + str(resource[Enums.ResourceType.QIC]) + " +" + str(income[Enums.IncomeType.GAIN_QIC]) 
	p_1.text = "   :  " + str(power[Enums.PowerArea.POWER1][PlayerState.PowerType.NORMAL]) + " +" + str(income[Enums.IncomeType.GAIN_POWER1])
	p_2.text = "   :  " + str(power[Enums.PowerArea.POWER2][PlayerState.PowerType.NORMAL]) 
	p_3.text = "   :  " + str(power[Enums.PowerArea.POWER3][PlayerState.PowerType.NORMAL]) + " +" + str(income[Enums.IncomeType.GAIN_POWER3])
	power_charge.number = str(income[Enums.IncomeType.CHARGE_POWER])
	pw.text = ""
	pg.text = "   :  " + str(power[Enums.PowerArea.POWER_GAIA][PlayerState.PowerType.NORMAL])
	vp.text = ""
	vp_gain.number = str(resource[Enums.ResourceType.VP])
	
	for area in m_power_area:
		if power[area][PlayerState.PowerType.SPECIAL]>0:
			var rect = ColorRect.new()
			rect.custom_minimum_size = Vector2(10,10)
			rect.color = Color.HOT_PINK
			m_power_area[area].add_child(rect)
			rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			rect.show_behind_parent = true
	c.self_modulate = Color.YELLOW
	o.self_modulate = Color.WHITE
	k.self_modulate = Color.SKY_BLUE
	q.self_modulate = Color.WEB_GREEN
	p_1.self_modulate = Color.PINK
	p_2.self_modulate = Color.PINK
	p_3.self_modulate = Color.PINK
	pw.self_modulate = Color.PINK
	pg.self_modulate = Color.LAWN_GREEN
	vp.self_modulate = Color.SANDY_BROWN

func update_building_UI():
	var buildings_isbuild = gamestate._players[m_id].buildings_isbuild
	var building_board = gamestate.get_player(m_id).get_faction().building_board
	#矿场
	miner.texture = building_board.miner_income_icon
	for n in 8:
		var button = miner_container.get_child(n) as Button
		button.flat = buildings_isbuild[Enums.BuildingType.MINER][n]
	#交易中心
	trading_center.texture = building_board.trading_center_income_icon
	for n in 4:
		var button = trading_center_container.get_child(n) as Button
		button.flat = buildings_isbuild[Enums.BuildingType.TRADING_CENTER][n]
	#实验室
	research_lab.texture = building_board.research_lab_income_icon
	for n in 3:
		var button = research_lab_container.get_child(n) as Button
		button.flat = buildings_isbuild[Enums.BuildingType.RESEARCH_LAB][n]
	
	for child in _3_power.get_children():
		_3_power.remove_child(child)
	if building_board.academies_base_building == Enums.BuildingType.TRADING_CENTER:
		_3_power.add_child(academies)
		_3_power.add_child(planetary_institue)
	else:
		_3_power.add_child(planetary_institue)
		_3_power.add_child(academies)
	_3_power.add_child(gaia)
	#学院
	ac_fold.visible = false
	academies.texture = building_board.academies_income_icon
	for n in 2:
		var button = academies_container.get_child(n) as Button
		button.flat = buildings_isbuild[Enums.BuildingType.ACADEMIES_LEFT][n]
		if n == 1:
			for connection in button.button_down.get_connections():
				button.button_down.disconnect(connection.callable)
			if gamestate.get_player(m_id).actions.has(building_board.academies_aciton.action_type):
				button.button_down.connect(func():action_activate.emit(building_board.academies_aciton.action_type))
				ac_fold.visible = not gamestate.get_player(m_id).actions[building_board.academies_aciton.action_type]
	#要塞
	sh_fold.visible = false
	special_action.visible = false
	for connection in planetary_container.button_down.get_connections():
		planetary_container.button_down.disconnect(connection.callable)
	planetary_institue.texture = building_board.planetary_institue_income_icon
	planetary_container.flat = buildings_isbuild[Enums.BuildingType.PLANETARY_INSTITUE][0]
	for effect in gamestate.get_player(m_id).get_faction().planetary_institue.effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.ACTION_GAIN:
			effect = effect as ActionGainConfig
			var action_type = effect.action_gain.action_type
			if gamestate.get_player(m_id).actions.has(action_type):
				planetary_container.button_down.connect(func():action_activate.emit(action_type))
				sh_fold.visible = not gamestate.get_player(m_id).actions[action_type]
	for ability in gamestate.get_player(m_id).abilities:
		if ability == 49:
			for action_type in ConfigLoader.get_ability_config(49).actions:
				if gamestate.get_player(m_id).actions.has(action_type):
					special_action.visible = true
					special_action.texture = ConfigLoader.get_action_config(action_type).icon
					planetary_container.button_down.connect(func():action_activate.emit(action_type))
					sh_fold.visible = not gamestate.get_player(m_id).actions[action_type]
	#if 
	#盖亚机子
	for n in 3:
		var button = gaia_container.get_child(n) as TextureRect
		button.texture = null
		button.visible = true
	for n in gamestate._players[m_id].get_gaia_available_count():
		var button = gaia_container.get_child(n) as TextureRect
		button.texture = GAIA
		button.visible = true
		button.modulate = gamestate._players[m_id].get_faction().get_faction_color()
	var gaia_available = gamestate._players[m_id].get_gaia_available_count()
	for n in range(gaia_available,gaia_available+gamestate.get_player(m_id).gaia_in_gaia_power):
		var button = gaia_container.get_child(n) as TextureRect
		button.texture = GAIA
		button.visible = true
		button.modulate = Color.LAWN_GREEN
	
	var gaia_level = gamestate.get_player(m_id).get_research_level(Enums.ResearchType.GAIA_PROJECT)
	var gaia_count:int = 0
	if gaia_level > 0 and gaia_level <=2:
		gaia_count = 1
	elif gaia_level <=3 and gaia_level>2:
		gaia_count = 2
	elif  gaia_level >3:
		gaia_count = 3
	var player_gaia_count = gamestate.get_player(m_id).get_gaia_count()
	for n in range(2 ,2-gaia_count+player_gaia_count,-1):
		var button = gaia_container.get_child(n) as TextureRect
		button.texture = GAIA_DESTROY
		button.visible = true
	
	
	#if faction.m_building_action_dict.has(faction.m_ac_action):
		#if faction.m_building_action_dict[faction.m_ac_action]:
			#add_fold_on_action(ac_action) 
	#if faction.m_sh_action!= -1 && faction.m_building_action_dict.has(faction.m_sh_action):
		#if faction.m_building_action_dict[faction.m_sh_action]:
			#add_fold_on_action(sh_action)
			
func update_tech_tile_UI():
	for child in tech_tile_1.get_children():
		child.queue_free()
		tech_tile_1.remove_child(child)
	for child in tech_tile_2.get_children():
		child.queue_free()
		tech_tile_2.remove_child(child)
	for child in tech_tile_3.get_children():
		child.queue_free()
		tech_tile_3.remove_child(child)
	var count_num:int = 0
	for type in gamestate.get_player(m_id).tech_tiles:
		var tile = Button.new()
		#tile.text = ConfigLoader.get_tech_tile_config(type).name
		tile.icon = ConfigLoader.get_tech_tile_config(type).icon
		tile.expand_icon = true
		
		tile.button_down.connect(func():select_tech_tile.emit(type))
		if count_num <5:
			tech_tile_1.add_child(tile)
		elif count_num<10:
			tech_tile_2.add_child(tile)
		else:
			tech_tile_3.add_child(tile)
		
		tile.set_custom_minimum_size(Vector2(60,50))
		if not is_local_player and SessionData.game_ui_type == SessionData.UIType.MOBILE:
			tile.set_custom_minimum_size(Vector2(48,40))
		count_num +=1
		if !gamestate.get_player(m_id).tech_tiles[type]:
			tile.set_disabled(true)
			continue
		for effect in  ConfigLoader.get_tech_tile_config(type).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.ACTION_GAIN:
				effect = effect as ActionGainConfig
				var action_type = effect.action_gain.action_type
				tile.button_down.connect(func():action_activate.emit(action_type))
				if not gamestate.get_player(m_id).actions[action_type]:
					var rect = TextureRect.new()
					rect.texture = ActionUI.FOLD
					tile.add_child(rect)
					rect.custom_minimum_size = Vector2(35,35)
					rect.grow_horizontal = Control.GROW_DIRECTION_BOTH
					rect.grow_vertical = Control.GROW_DIRECTION_BOTH
					rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				
		
		#if type == EnumGlobal.tech_type.pw4:
			#var action_type = EnumGlobal.tech_action.pw4
			#if faction.m_tech_action_dict[action_type]:
				#add_fold_on_action(tile)

func update_artifact_UI():
	for child in artifacts.get_children():
		child.queue_free()
		artifacts.remove_child(child)
	for type in gamestate.get_player(m_id).artifacts:
		var artifact = Button.new()
		#artifact.text = ConfigLoader.get_artifact_config(type).name
		artifact.icon = ConfigLoader.get_artifact_config(type).icon
		artifact.expand_icon = true
		artifacts.add_child(artifact)
		artifact.set_custom_minimum_size(Vector2(40,40))
		
func update_federation_UI():
	for child in federations.get_children():
		child.queue_free()
		federations.remove_child(child)
	for type in gamestate.get_player(m_id).federations:
		var fede = Button.new()
		fede.icon = ConfigLoader.get_federation_config(type[0]).icon
		fede.expand_icon = true
		fede.button_down.connect(func():select_federation.emit(type[0]))
		if not type[1]:
			fede.icon = ConfigLoader.get_federation_config(type[0]).icon_back
		federations.add_child(fede)
		fede.set_custom_minimum_size(Vector2(40,45))
		if not is_local_player and SessionData.game_ui_type == SessionData.UIType.MOBILE:
			fede.set_custom_minimum_size(Vector2(32,36))
func update_booster_UI():
	booster.visible = false
	booster_fold.visible = false
	faction_action.visible = false
	faction_fold.visible = false
	faction_terra.visible = false
	for connection in booster.button_down.get_connections():
			booster.button_down.disconnect(connection.callable)
	for connection in faction_action.button_down.get_connections():
			faction_action.button_down.disconnect(connection.callable)
	for child in faction_terra.get_children():
		child.queue_free()
		faction_terra.remove_child(child)
	for type in gamestate.get_player(m_id).booster:
		booster.visible = true
		booster_fold.visible = false
		booster.icon = ConfigLoader.get_booster_config(type).icon
		for effect in  ConfigLoader.get_booster_config(type).effect_config:
			if effect.effect_type == BaseEffectConfig.EffectType.ACTION_GAIN:
				effect = effect as ActionGainConfig
				var action_type = effect.action_gain.action_type
				booster.button_down.connect(func():action_activate.emit(action_type))
				booster_fold.visible =  not gamestate.get_player(m_id).actions[action_type]
	for action in gamestate.get_player(m_id).actions:
		if action == Enums.ActionType.RANGE2 or action == Enums.ActionType.TERRA2 or action == Enums.ActionType.ADVANCE_LOWEST_LEVEL or action == Enums.ActionType.PINK_GAIA:
			faction_action.visible = true
			faction_action.button_down.connect(func():action_activate.emit(action))
			faction_action.icon = ConfigLoader.get_action_config(action).icon
			faction_fold.visible =  not gamestate.get_player(m_id).actions[action]
			faction_action.flat = false
	if gamestate.get_player(m_id).get_faction().terraforming_board.terra_type == Enums.TerraformingType.PLAYER:
		faction_action.visible = true
		faction_action.icon = null
		faction_action.flat = true
		faction_terra.visible = true
		
		for planet in gamestate.get_player(m_id).planet_terraforming:
			if gamestate.get_player(m_id).planet_terraforming[planet] == 3 and planet != Enums.PlanetType.CYAN:
				var rect = ColorRect.new()
				rect.set_custom_minimum_size(Vector2(15,15))
				rect.set_color(ConfigLoader.get_planet_config(planet).color)
				faction_terra.add_child(rect)
func update_player_information_UI():
	var player_name:String
	if SessionData.current_mode == SessionData.GameMode.ONLINE:
		var peer = MultiplayerManager.player_to_peer(m_id)
		if peer ==-1:
			player_name = ""
		else:
			player_name = MultiplayerManager.peer_to_name[peer]
	elif SessionData.current_mode == SessionData.GameMode.LOCAL:
		if m_id == SessionData.player_id:
			player_name = SessionData.player_name
		else:
			player_name = ""
	
	player.icon = gamestate.get_player(m_id).get_faction().icon
	player.text = player_name
	if gamestate.get_player(m_id).get_faction().faction_type == Enums.FactionType.NONE:
		player.text += "\n "+str(gamestate._round_state.turn_order.find(m_id)+1)
	
	##玩家行动提示
	var should_my_turn = gamestate.get_current_player_id() == m_id and not gamestate._round_state.is_phase_triggered
	var should_my_request = not gamestate.get_player_pending_requests(m_id).is_empty()
	var should_act_now = should_my_turn or should_my_request
	if should_act_now:
		_start_flashing()
	else:
		_stop_flashing()
func _run_flash_animation():
	#return
	if not is_flashing:
		return
	tween = create_tween().set_loops()
	var sb = player.get_theme_stylebox("normal").duplicate()
	player.add_theme_stylebox_override("normal",sb)
	tween.tween_property(sb,"border_color",Color(0,0,0,0),0.5)
	tween.tween_property(sb,"border_color",Color(1,1,0,1),0.5)

func _start_flashing():
	is_flashing = true
	_run_flash_animation()

func _stop_flashing():
	is_flashing = false
	if tween:
		tween.kill()
		player.get_theme_stylebox("normal").border_color = Color(0,0,0,0)
func add_fold_on_action(action:Control):
	var rect = ColorRect.new()
	rect.set_custom_minimum_size(Vector2(10,10))
	rect.set_color(gamestate._players[m_id].get_faction().get_faction_color())
	action.add_child(rect)
	rect.set_anchors_preset(Control.PRESET_TOP_WIDE,true)
	m_action_fold_array.append(rect)


func refresh():
	pass
	#for action in faction.m_booster_action_dict:
		#faction.m_booster_action_dict[action] = false
	#for action in faction.m_building_action_dict:
		#faction.m_building_action_dict[action] = false
	#for action in faction.m_tech_action_dict:
		#faction.m_tech_action_dict[action] = false
	#for fold in m_action_fold_array:
		#if fold:
			#fold.queue_free()
	#for player in m_player_array:
		#for action in player.faction.m_booster_action_dict:
			#player.faction.m_booster_action_dict[action] = false
		#for action in player.faction.m_building_action_dict:
			#player.faction.m_building_action_dict[action] = false
		#for action in player.faction.m_tech_action_dict:
			#player.faction.m_tech_action_dict[action] = false
		#for fold in player.m_action_fold_array:
			#if fold:
				#fold.queue_free()	


func _on_player_button_down() -> void:
	if SessionData.current_mode == SessionData.GameMode.ONLINE:
		if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
			if SessionData.player_id != m_id:
				ServerManager.request_choose_seat.rpc_id(1,m_id)
			else:
				##退出座位
				ServerManager.request_choose_seat.rpc_id(1,-1)
		else:
			if SessionData.player_id != m_id:
				MultiplayerManager.request_seat(m_id)
			else:
				##退出座位
				MultiplayerManager.request_seat(-1)
	elif SessionData.current_mode == SessionData.GameMode.REPLAY:
		return
	else:
		if SessionData.player_id != m_id:
			MultiplayerManager._client_receive_seat(m_id)
