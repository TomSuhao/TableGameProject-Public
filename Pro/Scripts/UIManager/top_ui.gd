class_name TopUI
extends Control


signal return_lobby
signal load
signal undo_player
signal setting
enum BannerType{
	SELF,
	OTHER,
	WARNING
}

@onready var turn_container: HBoxContainer = $turn
@onready var planet_container: HBoxContainer = $planet
@onready var cyan: TextureRect = $planet/cyan
@onready var pink: TextureRect = $planet/pink
@onready var brown: TextureRect = $planet/brown
@onready var grey: TextureRect = $planet/grey
@onready var white: TextureRect = $planet/white
@onready var blue: TextureRect = $planet/blue
@onready var red: TextureRect = $planet/red
@onready var orange: TextureRect = $planet/orange
@onready var yellow: TextureRect = $planet/yellow
@onready var green: TextureRect = $planet/green
@onready var black: TextureRect = $planet/black

@onready var cyan_container: HBoxContainer = $planet/cyan/cyan_container
@onready var pink_container: HBoxContainer = $planet/pink/pink_container
@onready var brown_container: HBoxContainer = $planet/brown/brown_container
@onready var grey_container: HBoxContainer = $planet/grey/grey_container
@onready var white_container: HBoxContainer = $planet/white/white_container
@onready var blue_container: HBoxContainer = $planet/blue/blue_container
@onready var red_container: HBoxContainer = $planet/red/red_container
@onready var orange_container: HBoxContainer = $planet/orange/orange_container
@onready var yellow_container: HBoxContainer = $planet/yellow/yellow_container
@onready var green_container: HBoxContainer = $planet/green/green_container
@onready var black_container: HBoxContainer = $planet/black/black_container
@onready var sector_container: HBoxContainer = $MarginContainer_top_left/sector/sector/sector_container
@onready var deepspace_container: HBoxContainer = $MarginContainer_top_left/sector/deepspace/deepspace_container
@onready var type_container: HBoxContainer = $MarginContainer_top_left/sector/type/type_container

@onready var cyan_terra: Label = $planet/cyan/cyan_terra
@onready var brown_terra: Label = $planet/brown/brown_terra
@onready var grey_terra: Label = $planet/grey/grey_terra
@onready var white_terra: Label = $planet/white/white_terra
@onready var blue_terra: Label = $planet/blue/blue_terra
@onready var red_terra: Label = $planet/red/red_terra
@onready var orange_terra: Label = $planet/orange/orange_terra
@onready var yellow_terra: Label = $planet/yellow/yellow_terra
@onready var green_terra: Label = $planet/green/green_terra

@onready var prompt_banner: Label = $prompt_banner

var m_planet:Dictionary[Enums.PlanetType,TextureRect]
var m_container:Dictionary[Enums.PlanetType,HBoxContainer]
var space_container:Array[HBoxContainer]
var m_terra:Dictionary[Enums.PlanetType,Label]
var gamestate:GameState

func _ready() -> void:
	m_planet[Enums.PlanetType.BLUE] = blue
	m_planet[Enums.PlanetType.RED] = red
	m_planet[Enums.PlanetType.ORANGE] = orange
	m_planet[Enums.PlanetType.YELLOW] = yellow
	m_planet[Enums.PlanetType.BROWN] = brown
	m_planet[Enums.PlanetType.GREY] = grey
	m_planet[Enums.PlanetType.WHITE] = white
	m_planet[Enums.PlanetType.CYAN] = cyan
	m_planet[Enums.PlanetType.PINK] = pink
	m_planet[Enums.PlanetType.GREEN] = green
	m_planet[Enums.PlanetType.BLACK] = black
	
	m_container[Enums.PlanetType.BLUE] = blue_container
	m_container[Enums.PlanetType.RED] = red_container
	m_container[Enums.PlanetType.ORANGE] = orange_container
	m_container[Enums.PlanetType.YELLOW] = yellow_container
	m_container[Enums.PlanetType.BROWN] = brown_container
	m_container[Enums.PlanetType.GREY] = grey_container
	m_container[Enums.PlanetType.WHITE] = white_container
	m_container[Enums.PlanetType.CYAN] = cyan_container
	m_container[Enums.PlanetType.PINK] = pink_container
	m_container[Enums.PlanetType.GREEN] = green_container
	m_container[Enums.PlanetType.BLACK] = black_container
	
	m_terra[Enums.PlanetType.BLUE] = blue_terra
	m_terra[Enums.PlanetType.RED] = red_terra
	m_terra[Enums.PlanetType.ORANGE] = orange_terra
	m_terra[Enums.PlanetType.YELLOW] = yellow_terra
	m_terra[Enums.PlanetType.BROWN] = brown_terra
	m_terra[Enums.PlanetType.GREY] = grey_terra
	m_terra[Enums.PlanetType.WHITE] = white_terra
	m_terra[Enums.PlanetType.CYAN] = cyan_terra
	m_terra[Enums.PlanetType.GREEN] = green_terra
	
	space_container.append(sector_container)
	space_container.append(deepspace_container)
	space_container.append(type_container)
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_top_ui_update()
func on_top_ui_update():
	var game_round = gamestate._round_state
	##设置回合顺序
	for child in turn_container.get_children():
		child.queue_free()
	for id in game_round.turn_order:
		if game_round.pass_order.has(id):
			continue
		var rect = ColorRect.new()
		rect.custom_minimum_size = Vector2(30,30)
		rect.color = gamestate.get_player(id).get_faction().get_faction_color()
		turn_container.add_child(rect)
	var pass_label = Label.new()
	pass_label.custom_minimum_size = Vector2(40,30)
	pass_label.text = "pass"
	pass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pass_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	turn_container.add_child(pass_label)
	for id in game_round.pass_order:
		var rect = ColorRect.new()
		rect.custom_minimum_size = Vector2(30,30)
		rect.color = gamestate.get_player(id).get_faction().get_faction_color()
		turn_container.add_child(rect)
	##设置星球
	for child in planet_container.get_children():
		planet_container.remove_child(child)
	for type in m_container:
		for child in m_container[type].get_children():
			m_container[type].remove_child(child)
	for contain in space_container:
		for child in contain.get_children():
			contain.remove_child(child)
	
	planet_container.add_child(m_planet[Enums.PlanetType.CYAN])
	planet_container.add_child(m_planet[Enums.PlanetType.PINK])
	var player = gamestate.get_player(SessionData.player_id)
	if SessionData.player_id == -1:
		var home_planet = Enums.PlanetType.BLUE
		var index = PlanetConfig.PLANET_CYCLE.find(home_planet)
		var start_index = (index - 3 + 7)%7
		for i in 7:
			var current_index = (start_index + i) % 7
			planet_container.add_child(m_planet[current_index])
	else:
		if player.get_faction().get_terraforming_type() == Enums.TerraformingType.HOME:
			var home_planet = player.get_faction().get_home_planet()
			var index = PlanetConfig.PLANET_CYCLE.find(home_planet)
			var start_index = (index - 3 + 7)%7
			for i in 7:
				var current_index = (start_index + i) % 7
				planet_container.add_child(m_planet[current_index])
		elif player.get_faction().get_terraforming_type() == Enums.TerraformingType.SAME:
			var home_planet = Enums.PlanetType.BLUE
			var index = PlanetConfig.PLANET_CYCLE.find(home_planet)
			var start_index = (index - 3 + 7)%7
			for i in 7:
				var current_index = (start_index + i) % 7
				planet_container.add_child(m_planet[current_index])
		elif player.get_faction().get_terraforming_type() == Enums.TerraformingType.PLAYER:
			var home_planet = Enums.PlanetType.BLUE
			var index = PlanetConfig.PLANET_CYCLE.find(home_planet)
			var start_index = (index - 3 + 7)%7
			for i in 7:
				var current_index = (start_index + i) % 7
				planet_container.add_child(m_planet[current_index])
	
	planet_container.add_child(m_planet[Enums.PlanetType.GREEN])
	planet_container.add_child(m_planet[Enums.PlanetType.BLACK])
	##设置星球改造等级
	for planet in m_terra:
		if SessionData.player_id == -1:
			m_terra[planet].text = ""
		else:
			m_terra[planet].text = str(player.planet_terraforming[planet])
	##设置星球占领情况
	for id in gamestate._players:
		var p = gamestate.get_player(id)
		for planet in m_container:
			if MapSystem.calculate_specific_type_count(p,gamestate._board_state,planet) > 0:
				var rect = ColorRect.new()
				rect.custom_minimum_size = Vector2(10,10)
				rect.color = p.get_faction().get_faction_color()
				m_container[planet].add_child(rect)
				if planet == Enums.PlanetType.GREEN or planet == Enums.PlanetType.PINK:
					var label = Label.new()
					label.text = str(MapSystem.calculate_specific_type_count(p,gamestate._board_state,planet))
					label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
					label.label_settings = LabelSettings.new()
					label.label_settings.font_color = Color.BLACK
					label.label_settings.font_size = 10
					rect.add_child(label)
					label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
					label.grow_horizontal = Control.GROW_DIRECTION_BOTH
					label.grow_vertical = Control.GROW_DIRECTION_BOTH
	##设置星域占领情况
	for id in gamestate._players:
		var p = gamestate.get_player(id)
		for i in space_container.size():
			var value:int = 0
			if i == 0:
				value = MapSystem.calculate_player_sector_count(p,gamestate._board_state).size()
			elif i==1:
				value = MapSystem.calculate_player_deepspace_count(p,gamestate._board_state).size()
			elif i==2:
				value = MapSystem.calculate_player_type_count(p,gamestate._board_state).size()
			if value >0:
				var rect = ColorRect.new()
				rect.custom_minimum_size = Vector2(10,10)
				rect.color = p.get_faction().get_faction_color()
				space_container[i].add_child(rect)
				var label = Label.new()
				label.text = str(value)
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				label.label_settings = LabelSettings.new()
				label.label_settings.font_color = Color.BLACK
				label.label_settings.font_size = 10
				rect.add_child(label)
				label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				label.grow_horizontal = Control.GROW_DIRECTION_BOTH
				label.grow_vertical = Control.GROW_DIRECTION_BOTH
		
	##设置无座位提示
	if SessionData.player_id == -1:
		prompt_banner.modulate = Color.RED
		if SessionData.current_mode != SessionData.GameMode.REPLAY:
			prompt_banner.text = "请选择座位"
		else:
			prompt_banner.text = ""
func _on_update_prompt(prompt:String,type:BannerType):
	if SessionData.player_id == -1:
		prompt_banner.modulate = Color.RED
		if SessionData.current_mode != SessionData.GameMode.REPLAY:
			prompt_banner.text = "请选择座位"
		else:
			prompt_banner.text = ""
		return
	match type:
		BannerType.SELF:
			prompt_banner.modulate = Color.YELLOW
		BannerType.OTHER:
			prompt_banner.modulate = Color.WHITE
		BannerType.WARNING:
			prompt_banner.modulate = Color.RED
	prompt_banner.text = prompt
	

func set_player_action_label(msg:String):
	if msg == "":
		prompt_banner.modulate = Color.WHITE
		prompt_banner.text = "等待其他玩家行动"
	else:
		prompt_banner.text = msg
		prompt_banner.modulate = Color.WHITE


func _on_button_refresh_button_down() -> void:
	MultiplayerManager.request_full_sync()


func _on_button_return_button_down() -> void:
	return_lobby.emit()


func _on_button_save_button_down() -> void:
	Events.save_game.emit()


func _on_button_load_button_down() -> void:
	load.emit()


func _on_button_undo_button_down() -> void:
	undo_player.emit()


func _on_button_setting_button_down() -> void:
	setting.emit()
