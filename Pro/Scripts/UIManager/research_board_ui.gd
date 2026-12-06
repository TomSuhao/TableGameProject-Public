class_name  ResearchBoardUI
extends Control
signal select_tech_tile(type:Enums.TechTileType)
signal advance(type:Enums.ResearchType)
var window_type = UIManager.WindowType.RESEARCH


@onready var terra_5: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/Terra5/GridContainer
@onready var terra_4: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/Terra4/GridContainer
@onready var terra_3: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/Terra3/GridContainer
@onready var terra_2: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/Terra2/GridContainer
@onready var terra_1: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/Terra1/GridContainer
@onready var terra_0: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/Terra0/GridContainer
@onready var navi_5: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/Navi5/GridContainer
@onready var navi_4: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/Navi4/GridContainer
@onready var navi_3: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/Navi3/GridContainer
@onready var navi_2: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/Navi2/GridContainer
@onready var navi_1: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/Navi1/GridContainer
@onready var navi_0: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/Navi0/GridContainer
@onready var q_5: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/QIC/Q5/GridContainer
@onready var q_4: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/QIC/Q4/GridContainer
@onready var q_3: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/QIC/Q3/GridContainer
@onready var q_2: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/QIC/Q2/GridContainer
@onready var q_1: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/QIC/Q1/GridContainer
@onready var q_0: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/QIC/Q0/GridContainer
@onready var gaia_5: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Gaia/Gaia5/GridContainer
@onready var gaia_4: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Gaia/Gaia4/GridContainer
@onready var gaia_3: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Gaia/Gaia3/GridContainer
@onready var gaia_2: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Gaia/Gaia2/GridContainer
@onready var gaia_1: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Gaia/Gaia1/GridContainer
@onready var gaia_0: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Gaia/Gaia0/GridContainer
@onready var economy_5: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Economy/Economy5/GridContainer
@onready var economy_4: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Economy/Economy4/GridContainer
@onready var economy_3: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Economy/Economy3/GridContainer
@onready var economy_2: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Economy/Economy2/GridContainer
@onready var economy_1: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Economy/Economy1/GridContainer
@onready var economy_0: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Economy/Economy0/GridContainer
@onready var science_5: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Science/Science5/GridContainer
@onready var science_4: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Science/Science4/GridContainer
@onready var science_3: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Science/Science3/GridContainer
@onready var science_2: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Science/Science2/GridContainer
@onready var science_1: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Science/Science1/GridContainer
@onready var science_0: GridContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Science/Science0/GridContainer


@onready var button_advance_terraforming: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Advance_Button/Button_advance_terraforming
@onready var button_advance_navigation: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Advance_Button/Button_advance_navigation
@onready var button_advance_qic: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Advance_Button/Button_advance_QIC
@onready var button_advance_gaia: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Advance_Button/Button_advance_gaia
@onready var button_advance_economy: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Advance_Button/Button_advance_economy
@onready var button_advance_science: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Advance_Button/Button_advance_science

@onready var button_4c: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Tech_tile_1/Button_4c
@onready var button_kc: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Tech_tile_1/Button_kc
@onready var button_opw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Tech_tile_1/Button_opw
@onready var button_oq: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Tech_tile_1/Button_oq
@onready var button_type_k: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Tech_tile_1/Button_type_k
@onready var button_building: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Tech_tile_1/Button_building
@onready var button_4pw: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_2/Button_4pw
@onready var button_mg3: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_2/Button_mg3
@onready var button_7vp: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_2/Button_7vp
@onready var button_o3k: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_spaceship/Button_o3k
@onready var button_navi1: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_spaceship/Button_navi1
@onready var button_terra2_m: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_spaceship/Button_terra2_m
@onready var tech_tile_1: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Tech_tile_1
@onready var tech_tile_2: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_2
@onready var tech_tile_spaceship: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/tech_tile_spaceship

@onready var button_high_tech1: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/TextureRect/button_high_tech
@onready var button_high_tech2: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/TextureRect/button_high_tech
@onready var button_high_tech3: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/QIC/TextureRect/button_high_tech
@onready var button_high_tech4: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Gaia/TextureRect/button_high_tech
@onready var button_high_tech5: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Economy/TextureRect/button_high_tech
@onready var button_high_tech6: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Science/TextureRect/button_high_tech
@onready var button_high_tech7: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/level/additon_tech_tile/button_high_tech
@onready var additon_tech_tile: TextureRect = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/level/additon_tech_tile

@onready var terra_federation: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Terraforming/Terra5/terra_federation
@onready var black_planet: TextureRect =  $MarginContainer/Panel/MarginContainer/VBoxContainer/Research_board/Navigation/Navi5/black




var m_terra_array : Array[GridContainer]
var m_navi_array : Array[GridContainer]
var m_QIC_array : Array[GridContainer]
var m_gaia_array : Array[GridContainer]
var m_eco_array : Array[GridContainer]
var m_sci_array : Array[GridContainer]
var gamestate:GameState
var m_random_set = [0,1,2,3,4,5,6,7,8]
var m_random_spaceship = [0,1,2]
var m_tile_array :Array[Button]
var m_spaceship_tile_array:Array[Button]
var m_advance_array :Array[Button]
var m_advance_tile_array:Array[Button]
var m_player_dict ={}
var m_level_array:Array[Array]
var m_style_box = StyleBoxFlat.new()
func _ready() -> void:
	m_terra_array = [terra_0,terra_1,terra_2,terra_3,terra_4,terra_5]
	m_navi_array = [navi_0,navi_1,navi_2,navi_3,navi_4,navi_5]
	m_QIC_array = [q_0,q_1,q_2,q_3,q_4,q_5]
	m_gaia_array = [gaia_0,gaia_1,gaia_2,gaia_3,gaia_4,gaia_5]
	m_eco_array = [economy_0,economy_1,economy_2,economy_3,economy_4,economy_5]
	m_sci_array = [science_0,science_1,science_2,science_3,science_4,science_5]
	m_level_array = [m_terra_array,m_navi_array,m_QIC_array,m_gaia_array,m_eco_array,m_sci_array]
	m_tile_array=[
		button_4c,
		button_kc,
		button_opw,
		button_oq,
		button_type_k,
		button_building,
		button_4pw,
		button_mg3,
		button_7vp,
	]
	m_advance_array=[
		button_advance_terraforming,
		button_advance_navigation,
		button_advance_qic,
		button_advance_gaia,
		button_advance_economy,
		button_advance_science
	]
	m_spaceship_tile_array=[
		button_o3k,
		button_navi1,
		button_terra2_m
	]
	m_advance_tile_array = [
		button_high_tech1,
		button_high_tech2,
		button_high_tech3,
		button_high_tech4,
		button_high_tech5,
		button_high_tech6,
		button_high_tech7
	]
	
	m_style_box.bg_color = Color(0,0,0,0)
	m_style_box.set_border_width_all(3)
	m_style_box.border_color = Color(0,0,0)
	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_research_board_update()
func on_research_board_update():
	if not gamestate:
		return 
	var research = gamestate._research_state
	##设置科技板
	m_random_set = research._public_random
	m_random_spaceship = research._spaceship_random
	var random_advanced_tech = research._advanced_tech_random
	for n in m_tile_array.size():
		m_tile_array[n].get_parent().remove_child(m_tile_array[n])
	for n in m_spaceship_tile_array.size():
		m_spaceship_tile_array[n].get_parent().remove_child(m_spaceship_tile_array[n])
	for n in 6:
		tech_tile_1.add_child(m_tile_array[m_random_set[n]])
	for n in range(6,9):
		tech_tile_2.add_child(m_tile_array[m_random_set[n]])
	for n in 3:
		tech_tile_spaceship.add_child(m_spaceship_tile_array[m_random_spaceship[n]-9])
		tech_tile_spaceship.move_child(m_spaceship_tile_array[m_random_spaceship[n]-9],2+2*n)
	##设置高级科技板
	for n in 7:
		var tile_type = random_advanced_tech[n]
		for connection in m_advance_tile_array[n].button_down.get_connections():
			m_advance_tile_array[n].button_down.disconnect(connection.callable)
		m_advance_tile_array[n].icon = ConfigLoader.get_tech_tile_config(tile_type).icon
		m_advance_tile_array[n].button_down.connect(func():select_tech_tile.emit(tile_type))
		m_advance_tile_array[n].visible =  research.advanced_tech_tiles[tile_type]
	additon_tech_tile.texture = ConfigLoader.get_addition_tech_board_config(research._addition_board_random[0]).icon
	#设置科科技顶
	terra_federation.icon = ConfigLoader.get_federation_config(research._terra_federation_random[0]).icon
	terra_federation.visible =  !research.terra_federation_istaken
	black_planet.set_visible(research.lost_miner_isbuild)
	#设置城邦片
	
	##设置玩家科技等级
	for type in m_level_array:
		for level in type:
			for child in level.get_children():
				child.queue_free()
				
	for player_id in gamestate._players:
		var player = gamestate.get_player(player_id)
		var array : Array[ColorRect]
		for n in 6:
			var rect = ColorRect.new()
			rect.set_custom_minimum_size(Vector2(17,17))
			rect.set_color(player.get_faction().get_faction_color())
			var border = Panel.new()
			rect.add_child(border)
			border.set_custom_minimum_size(Vector2(17,17))
			border.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			border.add_theme_stylebox_override("panel",m_style_box)
			border.grow_horizontal = Control.GROW_DIRECTION_BOTH
			border.grow_vertical = Control.GROW_DIRECTION_BOTH
			array.append(rect)
		
		m_terra_array[player.get_research_level(Enums.ResearchType.TERRAFORMING)].add_child(array[0])
		m_navi_array[player.get_research_level(Enums.ResearchType.NAVIGATION)].add_child(array[1])
		m_QIC_array[player.get_research_level(Enums.ResearchType.ARTIFICIAL_INTELLIGENCE)].add_child(array[2])
		m_gaia_array[player.get_research_level(Enums.ResearchType.GAIA_PROJECT)].add_child(array[3])
		m_eco_array[player.get_research_level(Enums.ResearchType.ECONOMY)].add_child(array[4])
		m_sci_array[player.get_research_level(Enums.ResearchType.SCIENCE)].add_child(array[5])
#func set_tile_disabled(disable:bool,tech_array:Array = m_tech_array,spaceship_array:Array = m_spaceship_tech_array):
	#if disable:
		#for button in m_tile_array:
			#button.set_disabled(disable)
		#for button in m_spaceship_tile_array:
			#button.set_disabled(disable)
	#else:
		#for n in m_tech_array.size():
			#if tech_array.has(m_tech_array[n]):
				#m_tile_array[n].set_disabled(true)
			#else:
				#m_tile_array[n].set_disabled(false)
		#for n in m_spaceship_tile_array.size():
			#if tech_array.has(m_spaceship_tech_array[n]):
				#m_spaceship_tile_array[n].set_disabled(true)
			#elif !spaceship_array[m_random_spaceship.find(n)]:
				#m_spaceship_tile_array[n].set_disabled(true)
			#else:
				#m_spaceship_tile_array[n].set_disabled(false)
		
func set_advance_disabled(disable:bool):
	for button in m_advance_array:
		button.set_disabled(disable)

func _on_button_4c_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.C4)
	pass # Replace with function body.


func _on_button_kc_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.KC)
	pass # Replace with function body.


func _on_button_opw_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.OPW)
	pass # Replace with function body.


func _on_button_oq_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.OQ)
	pass # Replace with function body.


func _on_button_type_k_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.TYPE_K)
	pass # Replace with function body.


func _on_button_building_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.BIG_BUILDING)
	pass # Replace with function body.


func _on_button_4_pw_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.PW4)
	pass # Replace with function body.


func _on_button_mg_3_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.MG3)
	pass # Replace with function body.


func _on_button_7_vp_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.VP7)
	pass # Replace with function body.


func _on_button_advance_terraforming_button_down() -> void:
	advance.emit(Enums.ResearchType.TERRAFORMING)
	pass # Replace with function body.


func _on_button_advance_navigation_button_down() -> void:
	advance.emit(Enums.ResearchType.NAVIGATION)
	pass # Replace with function body.


func _on_button_advance_qic_button_down() -> void:
	advance.emit(Enums.ResearchType.ARTIFICIAL_INTELLIGENCE)
	pass # Replace with function body.


func _on_button_advance_gaia_button_down() -> void:
	advance.emit(Enums.ResearchType.GAIA_PROJECT)
	pass # Replace with function body.


func _on_button_advance_economy_button_down() -> void:
	advance.emit(Enums.ResearchType.ECONOMY)
	pass # Replace with function body.


func _on_button_advance_science_button_down() -> void:
	advance.emit(Enums.ResearchType.SCIENCE)
	pass # Replace with function body.


func _on_button_o_3k_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.OK3)
	pass # Replace with function body.


func _on_button_navi_1_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.NAVI1)
	pass # Replace with function body.


func _on_button_terra_2_m_button_down() -> void:
	select_tech_tile.emit(Enums.TechTileType.TERRA2_M)
	pass # Replace with function body.


func _on_button_close_button_down() -> void:
	self.hide()
