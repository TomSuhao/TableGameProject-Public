class_name MapUI
extends Node2D

signal map_clicked (coords:Vector2i)
signal map_unfocus
signal federation_select(federations:Array[Vector2i],game:GameState,player:PlayerState)

const STATION:Texture2D = preload("res://Assets/Images/特殊/station.png")
const  GLOW_SHADER = preload("res://Pro/Shader/building_glow.gdshader")
const HEX_RADIUS = 59

@onready var space_layer: TileMapLayer = $Space
@onready var hover_layer: TileMapLayer = $Hover
@onready var highlight_layer: TileMapLayer = $Highlight
@onready var focus_layer: TileMapLayer = $Focus

@onready var spaceship_1: TextureRect = $Spaceship/Spaceship1
@onready var spaceship_2: TextureRect = $Spaceship/Spaceship2
@onready var spaceship_3: TextureRect = $Spaceship/Spaceship3
@onready var spaceship_4: TextureRect = $Spaceship/Spaceship4
@onready var sector_1: Label = $Sector/Sector1
@onready var sector_2: Label = $Sector/Sector2
@onready var sector_3: Label = $Sector/Sector3
@onready var sector_4: Label = $Sector/Sector4
@onready var sector_5: Label = $Sector/Sector5
@onready var sector_6: Label = $Sector/Sector6
@onready var sector_7: Label = $Sector/Sector7
@onready var sector_8: Label = $Sector/Sector8
@onready var sector_9: Label = $Sector/Sector9
@onready var sector_10: Label = $Sector/Sector10
@onready var m_sector_collection: Control = $Sector
@onready var m_spaceship_collection: Control = $Spaceship
@onready var m_planet_collection: Control = $Planet
@onready var m_building_collection: Control = $Building
@onready var m_satellite_collection: Control = $Satellite
@onready var m_token_collection: Control = $Token
@onready var m_cooords_collection: Control = $Coords

var m_style_box = StyleBoxFlat.new()
var m_is_focus_mode = false
var m_input_enable = true
var m_hover_cell:Vector2i
var m_highlight_cell:Vector2i
var gamestate:GameState
var m_sector_array:Array[Label]
var m_multi_select:bool =  false
var m_multi_select_coords:Array[Vector2i]
var _hex_points_cache:PackedVector2Array
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	m_style_box.bg_color = Color(0,0,0,0)
	m_style_box.set_border_width_all(3)
	m_style_box.border_color = Color(0,0,0)
	_init_hex_points()
	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	_on_map_update()
func _input(event: InputEvent):
	highlight(event)
	if SessionData.game_ui_type == SessionData.UIType.PC:
		hover(event)
#func hightlight_cell():
	#if !m_is_focus_mode:
		#highlight_layer.set_cell(m_highlight_cell,22,Vector2i(2,0))
func _on_map_update():
	if not gamestate:
		return
	var tiles = gamestate._board_state.get_tiles()
	for planet in m_planet_collection.get_children():
		planet.queue_free()
	for building in m_building_collection.get_children():
		building.queue_free()
	for satellite in m_satellite_collection.get_children():
		satellite.queue_free()
	for child in m_token_collection.get_children():
		child.queue_free()
	for child in m_cooords_collection.get_children():
		child.queue_free()
	for pos in tiles:
		var tile:Tile = tiles[pos]
		var label = Label.new()
		label.text = str(pos)
		label.position = space_layer.map_to_local(pos)
		m_cooords_collection.add_child(label)
		match tile._tile_type:
			Enums.TileType.PLANET:
				var planet = TextureRect.new()
				planet.texture = ConfigLoader.get_planet_config(tile._planet_type).icon
				planet.custom_minimum_size = ConfigLoader.get_planet_config(tile._planet_type).map_size
				planet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				planet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				m_planet_collection.add_child(planet)
				planet.position = space_layer.map_to_local(tile.map_position)-ConfigLoader.get_planet_config(tile._planet_type).map_size/2
				if tile.has_building():
					for player_id in tile.get_building():
						var building = TextureRect.new()
						building.texture = ConfigLoader.get_building_config(tile.get_building()[player_id]).icon
						building.custom_minimum_size = ConfigLoader.get_building_config(tile.get_building()[player_id]).map_size
						building.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						building.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						building.modulate =  (gamestate.get_player(player_id).get_faction().get_faction_color())
						##添加shader
						if gamestate._board_state.is_building_in_federation(tile.map_position,player_id):
							var new_mat = ShaderMaterial.new()
							new_mat.shader = GLOW_SHADER
							new_mat.set_shader_parameter("glow_color",gamestate.get_player(player_id).get_faction().get_faction_color())
							building.material=  new_mat
						m_building_collection.add_child(building)
						if player_id == tile._owner_id:
							building.position = space_layer.map_to_local(tile.map_position) - ConfigLoader.get_building_config(tile.get_building()[player_id]).map_size/2 - Vector2(0,10)
						else:
							building.position = space_layer.map_to_local(tile.map_position)-Vector2(10,10)
							building.z_index = 1
					
			Enums.TileType.SPACESHIP:
				match tile._spaceship_type:
					Enums.SpaceshipType.GAIA_FEDERATION:
						spaceship_1.position = space_layer.map_to_local(tile.map_position)-Vector2(45,45)
					Enums.SpaceshipType.ERIDANI_EMPIRE:
						spaceship_2.position = space_layer.map_to_local(tile.map_position)-Vector2(45,45)
					Enums.SpaceshipType.VOKRON_DIRECTORATE:
						spaceship_3.position = space_layer.map_to_local(tile.map_position)-Vector2(45,45)
					Enums.SpaceshipType.NAUTILAKS:
						spaceship_4.position = space_layer.map_to_local(tile.map_position)-Vector2(45,45)
			Enums.TileType.SPACE:
				var container = GridContainer.new()
				container.columns = 2
				container.set_custom_minimum_size(Vector2(60,60))
				container.position = space_layer.map_to_local(tile.map_position)-Vector2(30,30)
				container.add_theme_constant_override("h_separation",20)
				container.add_theme_constant_override("v_separation",20)
				m_satellite_collection.add_child(container)
				for id in tile._statellites:
					if tile._statellites[id] == Tile.SatelliteType.NORMAL:
						var rect = ColorRect.new()
						rect.color = gamestate.get_player(id).get_faction().get_faction_color()
						rect.set_custom_minimum_size(Vector2(22,22))
						var border = Panel.new()
						rect.add_child(border)
						border.set_custom_minimum_size(Vector2(22,22))
						border.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
						border.add_theme_stylebox_override("panel",m_style_box)
						border.grow_horizontal = Control.GROW_DIRECTION_BOTH
						border.grow_vertical = Control.GROW_DIRECTION_BOTH
						container.add_child(rect)
					else:
						var rect = TextureRect.new()
						rect.texture = STATION
						rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						rect.set_custom_minimum_size(Vector2(70,70))
						rect.position = space_layer.map_to_local(tile.map_position) - Vector2(35,35)
						m_satellite_collection.add_child(rect)
		for player_id in tile._special_token:
			if tile._special_token[player_id] == Tile.SpecialTokenType.POWER_RING:
				var circle = Control.new()
				circle.set_custom_minimum_size(Vector2(30,30))
				circle.draw.connect(func():circle.draw_circle(Vector2(0,0),40,gamestate.get_player(player_id).get_faction().get_faction_color(),false,6))
				circle.position = space_layer.map_to_local(tile.map_position)
				m_token_collection.add_child(circle)
	m_sector_array = [sector_1,sector_2,sector_3,sector_4,sector_5,sector_6,sector_7,sector_8,sector_9,sector_10]
	for n in m_sector_array.size():
		m_sector_array[n].position = space_layer.map_to_local(SectorConfig.POSITION[gamestate._board_state._sector_random.find(n)])-Vector2(33,33)
	focus_layer.clear()
	highlight_layer.clear()
	m_multi_select_coords.clear()
	for coords in MapSystem.calculate_neibour_planet(gamestate._board_state):
		focus_layer.set_cell(coords,22,Vector2i(2,0),2)
func toggle_multi_select():
	m_multi_select = !m_multi_select
	if SessionData.player_id == -1:
		m_multi_select = false
	if !m_multi_select:
		focus_layer.clear()
		highlight_layer.clear()
		m_multi_select_coords.clear()
func close_multi_select():
	if m_multi_select:
		focus_layer.clear()
		highlight_layer.clear()
		m_multi_select_coords.clear()
		m_multi_select = false
func highlight(event : InputEvent):
	if !m_input_enable:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.is_pressed():
			var global_clicked = get_global_mouse_position()
			var pos_clicked = space_layer.local_to_map(to_local(global_clicked))
			if !m_is_focus_mode:
				if m_multi_select :
					if space_layer.get_cell_source_id(pos_clicked) != -1:
						if not FederationSystem.can_federation_select(gamestate.get_player(SessionData.player_id),gamestate._board_state,pos_clicked):
							return
						if focus_layer.get_cell_source_id(pos_clicked) == -1:
							var builidngs = FederationSystem.get_building_cluster(gamestate.get_player(SessionData.player_id),gamestate._board_state,pos_clicked)
							for coords in builidngs:
								if not m_multi_select_coords.has(coords):
									m_multi_select_coords.append(coords)
								focus_layer.set_cell(coords,22,Vector2i(2,0),2)
							federation_select.emit(m_multi_select_coords,gamestate,gamestate.get_player(SessionData.player_id))
							var path = FederationSystem.calculate_deep_BFS_federation_path(gamestate.get_player(SessionData.player_id),gamestate._board_state,m_multi_select_coords)
							highlight_layer.clear()
							for coords in path:
								highlight_layer.set_cell(coords,22,Vector2i(2,0))
							
						else:
							var builidngs = FederationSystem.get_building_cluster(gamestate.get_player(SessionData.player_id),gamestate._board_state,pos_clicked)
							for coords in builidngs:
								focus_layer.erase_cell(coords)
								m_multi_select_coords.erase(coords)
							federation_select.emit(m_multi_select_coords,gamestate,gamestate.get_player(SessionData.player_id))
							highlight_layer.clear()
							
				else:
					if space_layer.get_cell_source_id(pos_clicked) != -1:
						highlight_layer.set_cell(m_highlight_cell,-1)
						highlight_layer.set_cell(pos_clicked,22,Vector2i(2,0))
						m_highlight_cell = pos_clicked
						map_clicked.emit(m_highlight_cell)
					else :
						highlight_layer.set_cell(m_highlight_cell,-1)
						map_unfocus.emit()
			else:
				if highlight_layer.get_cell_source_id(pos_clicked) != -1:
					m_highlight_cell = pos_clicked
					map_clicked.emit(m_highlight_cell)
				else:
					map_unfocus.emit()
			
				
func hover(event : InputEvent):
	if !m_input_enable:
		return
	if event is InputEventMouseMotion:
		var global_hover = get_global_mouse_position()
		var pos_hover = space_layer.local_to_map(to_local(global_hover))
		if space_layer.get_cell_source_id(pos_hover) != -1:
				hover_layer.set_cell(m_hover_cell,-1)
				hover_layer.set_cell(pos_hover,22,Vector2i(3,0))
				m_hover_cell = pos_hover
				
		else:
			hover_layer.set_cell(m_hover_cell,-1)

func _init_hex_points():
	_hex_points_cache.clear()
	for i in 6:
		var angle_deg = 60*i - 30
		var angle_rad = deg_to_rad(angle_deg)
		_hex_points_cache.append(Vector2(cos(angle_rad),sin(angle_rad))*HEX_RADIUS)
	
func play_build_flash_anim(coords:Vector2i):
	# 1. 网格坐标转像素坐标 (获取该格子中心点在地图上的实际像素位置)
	var pixel_pos:Vector2 = space_layer.map_to_local(coords)
	
	# 2. 动态创建一个 Line2D 节点
	var flash_line = Line2D.new()
	flash_line.points = _hex_points_cache
	flash_line.position = pixel_pos
	flash_line.width = 4.0
	flash_line.default_color = Color(1.0, 1.0, 0.595, 1.0) # 黄色，初始透明度为 0
	flash_line.closed = true
	flash_line.joint_mode = Line2D.LINE_JOINT_SHARP
	
	 # 将临时生成的闪烁线加入到地图中
	add_child(flash_line)
	
	# 3. 创建动画
	var tween = create_tween()
	tween.set_loops(3) # 闪烁 3 次
	
	# 渐亮与渐暗
	tween.tween_property(flash_line, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE)
	tween.tween_property(flash_line, "modulate:a", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
	
	# 4. 等待动画结束，然后清理掉这个节点！
	await tween.finished
	flash_line.queue_free()
#func focus_type(type:EnumGlobal.planets_type):
	#var array : Array[Vector2i]
	#for cell in m_cell_dict:
		#if m_cell_dict[cell].m_planet&&m_cell_dict[cell].m_planet.get_type() == type:
			#array.append(m_cell_dict[cell].m_map_pos)
	#focus(array)
	
#func focus(focus_array : Array):
	#m_is_focus_mode = true
	#hover_layer.set_enabled(false)
	#m_sector_collection.set_modulate(Color(0.33,0.33,0.33))
	#m_spaceship_collection.set_modulate(Color(0.33,0.33,0.33))
	##m_building_collection.set_modulate(Color(0.33,0.33,0.33))
	#for cell in m_cell_dict:
		#if m_cell_dict[cell].m_planet:
			#m_cell_dict[cell].m_planet.set_modulate(Color(0.33,0.33,0.33))
	#for focus in focus_array:
		#highlight_layer.set_cell(focus,22,Vector2i(2,0))
		#m_cell_dict[focus].m_planet.set_modulate(Color(1,1,1))
#func unfocus():
	#m_is_focus_mode = false
	#hover_layer.set_enabled(true)
	#m_sector_collection.set_modulate(Color(1,1,1))
	#m_spaceship_collection.set_modulate(Color(1,1,1))
	##m_building_collection.set_modulate(Color(1,1,1))
	#for cell in m_cell_dict:
		#if m_cell_dict[cell].m_planet:
			#m_cell_dict[cell].m_planet.set_modulate(Color(1,1,1))
	#for cell in highlight_layer.get_used_cells():
		#highlight_layer.set_cell(cell,-1)
	#pass
	#


#func _on_build(cell : Cells):
	#m_building_collection.add_child(cell.m_building)
	#cell.m_building.position = space_layer.map_to_local(cell.m_map_pos)
	#pass
#
#func _on_remove_building(building : Buildings):
	#m_building_collection.remove_child(building)
	#pass
#
#
#func _on_window_manager_window_change(is_show: bool) -> void:
	#m_input_enable = !is_show
	#pass # Replace with function body.
