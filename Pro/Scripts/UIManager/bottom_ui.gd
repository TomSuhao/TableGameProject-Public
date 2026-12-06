class_name BottomUI
extends Control

signal build(type:Enums.BuildingType)
signal pass_turn
signal window_bottom(type:UIManager.WindowType)
signal confirm
signal undo
signal enter_spaceship
signal federation_selected
signal federate
signal special_action
signal place_building
signal rotate_60
signal confirm_map

#========常数==========
const SHOW = 1
const DISABLE = 0
const HIDE = -1
#----------行动按钮----------
@onready var button_build_miner: Button = $Build_Button/Button_Build_miner
@onready var button_build_trading_center: Button = $Build_Button/Button_Build_trading_center
@onready var button_build_research_lab: Button = $Build_Button/Button_Build_research_lab
@onready var button_build_academines_left: Button = $Build_Button/Button_Build_academines_left
@onready var button_build_academines_right: Button = $Build_Button/Button_Build_academines_right
@onready var button_build_planetary_institute: Button = $Build_Button/Button_Build_planetary_institute
@onready var button_enter_spaceship: Button = $Build_Button/Button_enter_spaceship
@onready var button_gaia: Button = $Build_Button/Button_Gaia
@onready var button_pass: Button = $Build_Button/Button_Pass
@onready var button_build_lost_miner: Button = $Build_Button/Button_Build_lost_miner
@onready var button_special_action: Button = $Build_Button/Button_special_action
@onready var button_place_building: Button = $Build_Button/Button_place_building
@onready var button_federation: Button = $Build_Button/Button_Federation
@onready var button_rotate_60: Button = $Build_Button/Button_rotate_60
@onready var button_confirm_map: Button = $Build_Button/Button_confirm_map

#--------界面按钮-----------
@onready var button_faction: Button = $button_right/Button_faction
@onready var button_exchange: Button = $button_left/Button_Exchange
@onready var button_round: Button = $button_left/Button_Round
#-------确认撤回按钮--------
@onready var button_reset: Button = $button_right/Button_Reset
@onready var button_confirm: Button = $button_right/Button_Confirm
#---------联邦按钮----------
@onready var button_federations: Button = $button_left/Button_Federations

@onready var build_button: Control = $Build_Button


var m_build_array : Array[Button]
var m_is_only_build = false
var m_is_range = false
var m_is_get_tech = false
var gamestate:GameState
var action_to_button:Dictionary[String,Button]
var federation_active = false

func _ready() -> void:
	
	m_build_array = [button_build_miner,button_build_trading_center,button_build_research_lab,
					button_build_planetary_institute,button_build_academines_left,
					button_build_academines_right,button_gaia]
					
	action_to_button["build_m"] = button_build_miner
	action_to_button["build_tc"] = button_build_trading_center
	action_to_button["build_sh"] = button_build_planetary_institute
	action_to_button["build_rl"] = button_build_research_lab
	action_to_button["build_ac1"] = button_build_academines_left
	action_to_button["build_ac2"] = button_build_academines_right
	action_to_button["build_lm"] = button_build_lost_miner
	action_to_button["enter_ship"] = button_enter_spaceship
	action_to_button["gaia"] = button_gaia
	action_to_button["pass"] = button_pass
	action_to_button["rotate"] = button_rotate_60
	action_to_button["confirm_map"] = button_confirm_map
	action_to_button["place"] = button_place_building
	action_to_button["special"] = button_special_action
	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_bottom_ui_update()

func _on_update_action_button(action_dict:Dictionary[String,bool]):
	hide_all()
	if SessionData.player_id == -1:
		return
	for action in action_dict:
		action_to_button[action].show()
		action_to_button[action].set_disabled(not action_dict[action])
				
func set_federation_active(active:bool):
	federation_active = active
	button_federation.visible = federation_active
func on_bottom_ui_update():
	var game_round = gamestate._round_state
	if SessionData.player_id == -1:
		for child in build_button.get_children():
			child.visible = false
	button_round.text = "回合: "+str(game_round.current_round)

func hide_all():
	for child in build_button.get_children():
				child.set_visible(false)

#func show_only(gamestate:Turn_manager.GameStateType,cell:Cells):
		#
	#if gamestate == Turn_manager.GameStateType.Game_round:
		#
		#if !cell:			
			#if !m_is_only_build:
				#hide_all()
				#button_pass.set_visible(true)
			#return
		#else:
			#hide_all()
		#if !cell.m_isPlanet:
			#if cell.m_isSpaceship:
				#button_enter_spaceship.set_visible(true)
			#else:
				#button_pass.set_visible(true)
				#if m_is_only_build:
					#set_only_build(true,m_building_type,m_is_range)
		#elif cell.m_isPlanet && !cell.m_isBuild:
			#if cell.m_planet.get_type() == EnumGlobal.planets_type.Purple:
				#button_build_gaia.set_visible(true)
			#else:
				#button_build_miner.set_visible(true)
		#elif cell.m_isBuild:
			#match cell.m_building.get_type():
				#EnumGlobal.building_type.Miner:
					#button_build_trading_center.set_visible(true)
				#EnumGlobal.building_type.Trading_center:
					#button_build_research_lab.set_visible(true)
				#EnumGlobal.building_type.Research_lab:
					#button_build_planetary_institute.set_visible(true)
					#button_build_academines_left.set_visible(true)
					#button_build_academines_right.set_visible(true)
				#EnumGlobal.building_type.Gaiaformer:
					#button_build_miner.set_visible(true)
		#if !m_is_only_build:
			#button_pass.set_visible(true)
#
	#elif gamestate == Turn_manager.GameStateType.Place_building:
		#set_only_build(true,m_building_type,m_is_range)	
#
#
#
#func set_only_build(only_build:bool,type:EnumGlobal.building_type = EnumGlobal.building_type.Miner,is_range:bool = false):
	#if only_build:
		#m_is_only_build = true
		#for child in build_button.get_children():
			#child.set_disabled(true)
			#child.set_visible(false)
		#m_build_array[type].set_disabled(false)
		#m_build_array[type].set_visible(true)
		#m_building_type = type
		#if is_range:
			#button_build_gaia.set_disabled(false)
			#button_enter_spaceship.set_disabled(false)
			#button_build_gaia.set_visible(true)
			#button_enter_spaceship.set_visible(true)
			#m_is_range = is_range
	#else:
		#for child in build_button.get_children():
			#child.set_disabled(false)
	#

func set_action_button_disabled(disabled:bool):
	for child in build_button.get_children():
		child.set_disabled(disabled)
	button_reset.set_disabled(disabled)
	button_confirm.set_disabled(disabled)
	button_federations.set_disabled(disabled)
	if gamestate.current_game_phase == GameState.GamePhaseType.ROTATE_SECTOR:
		button_reset.set_disabled(true)
		button_confirm.set_disabled(true)
		button_federations.set_disabled(true)


func _on_button_build_miner_button_down() -> void:
	build.emit(Enums.BuildingType.MINER)
	pass # Replace with function body.


func _on_button_build_trading_center_button_down() -> void:
	build.emit(Enums.BuildingType.TRADING_CENTER)
	pass # Replace with function body.


func _on_button_build_research_lab_button_down() -> void:
	build.emit(Enums.BuildingType.RESEARCH_LAB)
	pass # Replace with function body.


func _on_button_build_academines_button_down() -> void:
	build.emit(Enums.BuildingType.ACADEMIES_LEFT)
	pass # Replace with function body.


func _on_button_build_planetary_institute_button_down() -> void:
	build.emit(Enums.BuildingType.PLANETARY_INSTITUE)
	pass # Replace with function body.


func _on_button_next_round_button_down() -> void:
	pass_turn.emit()
	pass # Replace with function body.



func _on_button_build_academines_right_button_down() -> void:
	build.emit(Enums.BuildingType.ACADEMIES_RIGHT)
	pass # Replace with function body.


func _on_button_round_button_down() -> void:
	window_bottom.emit(UIManager.WindowType.ROUND)
	pass # Replace with function body.


func _on_button_research_button_down() -> void:
	window_bottom.emit(UIManager.WindowType.RESEARCH)
	pass # Replace with function body.


func _on_button_federations_button_down() -> void:
	federation_selected.emit()
	pass # Replace with function body.


func _on_button_actions_button_down() -> void:
	window_bottom.emit(UIManager.WindowType.ACTION)
	pass # Replace with function body.



func _on_button_exchange_button_down() -> void:
	window_bottom.emit(UIManager.WindowType.EXCHANGE)
	pass # Replace with function body.


func _on_button_reset_button_down() -> void:
	undo.emit()
	pass # Replace with function body.


func _on_button_scoring_button_down() -> void:
	window_bottom.emit(UIManager.WindowType.SCORE)
	pass # Replace with function body.


func _on_button_record_button_down() -> void:
	window_bottom.emit(UIManager.WindowType.RECORD)
	pass # Replace with function body.


func _on_button_confirm_button_down() -> void:
	confirm.emit()
	pass # Replace with function body.


func _on_button_faction_button_down() -> void:
	window_bottom.emit(UIManager.WindowType.FACTION)
	pass # Replace with function body.


func _on_button_enter_spaceship_button_down() -> void:
	enter_spaceship.emit()
	pass # Replace with function body.


func _on_button_gaia_button_down() -> void:
	build.emit(Enums.BuildingType.GAIAFORMER)
	pass # Replace with function body.


func _on_window_manager_window_change(is_show: bool) -> void:
	if is_show:
		hide_all()
	pass # Replace with function body.


func _on_button_build_lost_miner_button_down() -> void:
	build.emit(Enums.BuildingType.LOSTMINER)


func _on_button_federation_button_down() -> void:
	federate.emit()



func _on_button_special_action_button_down() -> void:
	special_action.emit()


func _on_button_place_building_button_down() -> void:
	place_building.emit()


func _on_button_rotate_60_button_down() -> void:
	rotate_60.emit()

func _on_button_confirm_map_button_down() -> void:
	confirm_map.emit()
