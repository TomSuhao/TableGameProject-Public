class_name MiniWindow
extends Control

const PUBLIC_ACTION_COLOR:Color = Color(0.66,0.24,0.53)
const QIC_ACTION_COLOR:Color = Color(0,0.66,0)
const CREDIT_ACTION_COLOR:Color = Color.YELLOW
const KNOWLEDGE_ACTION_COLOR:Color = Color(0.36,0.77,1)
const TERRA_ACTION_COLOR:Color = Color(0.76,0.55,0.29)
const ORE_ACTION_COLOR:Color = Color.WHITE
const ACTION_USED:Color = Color.DIM_GRAY

@onready var terra: VBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer2/HBoxContainer/terra
@onready var navi: VBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer2/HBoxContainer/navi
@onready var qic: VBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer2/HBoxContainer/qic
@onready var gaia: VBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer2/HBoxContainer/gaia
@onready var eco: VBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer2/HBoxContainer/eco
@onready var sci: VBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer2/HBoxContainer/sci
@onready var spaceship_1: HBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer/spaceship1
@onready var spaceship_2: HBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer/spaceship2
@onready var spaceship_3: HBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer/spaceship3
@onready var spaceship_4: HBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer/spaceship4
@onready var pubilc: HBoxContainer = $MarginContainer/Panel/HBoxContainer/VBoxContainer/pubilc


var gamestate:GameState
var m_level_array:Array[VBoxContainer]
var m_spaceship_array:Array[HBoxContainer]
var m_spaceship_action_color_array:Dictionary[Enums.SpaceshipType,Array]
var m_action_color_array:Array[Color]
func _ready() -> void:
	m_level_array = [terra,navi,qic,gaia,eco,sci]
	m_spaceship_array = [spaceship_1,spaceship_2,spaceship_3,spaceship_4]
	m_spaceship_action_color_array[Enums.SpaceshipType.GAIA_FEDERATION] = [QIC_ACTION_COLOR,PUBLIC_ACTION_COLOR,CREDIT_ACTION_COLOR]
	m_spaceship_action_color_array[Enums.SpaceshipType.ERIDANI_EMPIRE] = [QIC_ACTION_COLOR,PUBLIC_ACTION_COLOR,CREDIT_ACTION_COLOR]
	m_spaceship_action_color_array[Enums.SpaceshipType.VOKRON_DIRECTORATE] = [QIC_ACTION_COLOR,PUBLIC_ACTION_COLOR,KNOWLEDGE_ACTION_COLOR]
	m_spaceship_action_color_array[Enums.SpaceshipType.NAUTILAKS] = [QIC_ACTION_COLOR,PUBLIC_ACTION_COLOR,KNOWLEDGE_ACTION_COLOR]
	m_action_color_array = [KNOWLEDGE_ACTION_COLOR,TERRA_ACTION_COLOR,ORE_ACTION_COLOR,CREDIT_ACTION_COLOR,KNOWLEDGE_ACTION_COLOR,TERRA_ACTION_COLOR,PUBLIC_ACTION_COLOR]

func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_mini_window_update()

func on_mini_window_update():
	for type in m_level_array:
		for level in type.get_children():
			for child in level.get_children():
				level.remove_child(child)
				child.queue_free()
				
	##设置科技面板
	for type in m_level_array:
		for level in type.get_children():
			var containner = GridContainer.new()
			containner.columns = 2
			level.add_child(containner)
			containner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			containner.grow_vertical = Control.GROW_DIRECTION_BOTH
			containner.grow_horizontal = Control.GROW_DIRECTION_BOTH
			containner.add_theme_constant_override("v_separation",2)
	for player_id in gamestate._players:
		var player = gamestate.get_player(player_id)
		var array : Array[ColorRect]
		for n in 6:
			var rect = ColorRect.new()
			rect.set_custom_minimum_size(Vector2(6,6))
			rect.set_color(player.get_faction().get_faction_color())
			array.append(rect)
		
		terra.get_child(5-player.get_research_level(Enums.ResearchType.TERRAFORMING)).get_child(0).add_child(array[0])
		navi.get_child(5-player.get_research_level(Enums.ResearchType.NAVIGATION)).get_child(0).add_child(array[1])
		qic.get_child(5-player.get_research_level(Enums.ResearchType.ARTIFICIAL_INTELLIGENCE)).get_child(0).add_child(array[2])
		gaia.get_child(5-player.get_research_level(Enums.ResearchType.GAIA_PROJECT)).get_child(0).add_child(array[3])
		eco.get_child(5-player.get_research_level(Enums.ResearchType.ECONOMY)).get_child(0).add_child(array[4])
		sci.get_child(5-player.get_research_level(Enums.ResearchType.SCIENCE)).get_child(0).add_child(array[5])
	##设置舰队进入情况
	for ship in m_spaceship_array:
		for child in ship.get_child(0).get_children():
			ship.get_child(0).remove_child(child)
			child.queue_free()
		var containner = GridContainer.new()
		containner.columns = 2
		ship.get_child(0).add_child(containner)
		containner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		containner.grow_vertical = Control.GROW_DIRECTION_BOTH
		containner.grow_horizontal = Control.GROW_DIRECTION_BOTH
			
	for spaceship in gamestate._action_state.spaceship_player:
		for player_id in gamestate._action_state.spaceship_player[spaceship]:
			var rect = ColorRect.new()
			rect.set_custom_minimum_size(Vector2(7,7))
			rect.set_color(gamestate.get_player(player_id).get_faction().get_faction_color())
			m_spaceship_array[spaceship].get_child(0).get_child(0).add_child(rect)
	##设置公共行动状态
	var num:int = 0
	for action in ConfigLoader.get_action_board_config(gamestate._action_state.action_board_id).actions:
		if gamestate._action_state.actions[action.action_type]:
			pubilc.get_child(num).color = m_action_color_array[num]
		else:
			pubilc.get_child(num).color = ACTION_USED
		num+=1
	##设置舰队行动状态
	var spaceship_board = ConfigLoader.get_spaceship_board_config(gamestate._action_state.spaceship_board_id)
	num = 1
	for action in spaceship_board.gaia_federation_action:
		if gamestate._action_state.actions[action.action_type]:
			spaceship_1.get_child(num).color = m_spaceship_action_color_array[Enums.SpaceshipType.GAIA_FEDERATION][num-1]
		else:
			spaceship_1.get_child(num).color =ACTION_USED
		num+=1
	num = 1
	for action in spaceship_board.eridani_empire_action:
		if gamestate._action_state.actions[action.action_type]:
			spaceship_2.get_child(num).color = m_spaceship_action_color_array[Enums.SpaceshipType.ERIDANI_EMPIRE][num-1]
		else:
			spaceship_2.get_child(num).color =ACTION_USED
		num+=1
	num = 1
	for action in spaceship_board.vokron_directorate_action:
		if gamestate._action_state.actions[action.action_type]:
			spaceship_3.get_child(num).color = m_spaceship_action_color_array[Enums.SpaceshipType.VOKRON_DIRECTORATE][num-1]
		else:
			spaceship_3.get_child(num).color =ACTION_USED
		num+=1
	num = 1
	for action in spaceship_board.nautilaks_action:
		if gamestate._action_state.actions[action.action_type]:
			spaceship_4.get_child(num).color = m_spaceship_action_color_array[Enums.SpaceshipType.NAUTILAKS][num-1]
		else:
			spaceship_4.get_child(num).color =ACTION_USED
		num+=1
