class_name FactionBoardUI
extends Control

signal choose_faction(type:Enums.FactionType)
@onready var button_超星: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_超星
@onready var button_伊塔: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_伊塔
@onready var button_人类: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_人类
@onready var button_海豚: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_海豚
@onready var button_火鸡: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_火鸡
@onready var button_蜂人: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_蜂人
@onready var button_精矿: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_精矿
@onready var button_火人: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_火人
@onready var button_异空: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_异空
@onready var button_格伦: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_格伦
@onready var button_大使: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_大使
@onready var button_利爪: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_利爪
@onready var button_章鱼: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_章鱼
@onready var button_机器: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_机器
@onready var button_女王: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_女王
@onready var button_智械: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_智械
@onready var button_主角: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_主角
@onready var button_巨人: Button = $MarginContainer/Panel/MarginContainer/GridContainer/Button_巨人
@onready var faction: HBoxContainer = $MarginContainer/Panel/MarginContainer/faction

var gamestate:GameState
var m_faction_array : Array[Button]
var window_type = UIManager.WindowType.FACTION

func _ready() -> void:
	m_faction_array = [
		button_超星,
		button_伊塔,
		button_人类,
		button_海豚,
		button_火鸡,
		button_蜂人,
		button_精矿,
		button_火人,
		button_异空,
		button_格伦,
		button_大使,
		button_利爪,
		button_章鱼,
		button_机器,
		button_女王,
		button_智械,
		button_主角,
		button_巨人,
	]
	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_faction_board_update()
	
func on_faction_board_update():
	##设置种族随机
	for child in faction.get_children():
		child.queue_free()
	for type in gamestate._board_state._faction_random:
		var rect = ColorRect.new()
		rect.custom_minimum_size = Vector2(30,30)
		for value in Enums.FactionType.values():
			if ConfigLoader.get_faction_config(value).get_home_planet() == type:
				rect.color = ConfigLoader.get_faction_config(value).get_faction_color()
				break
		faction.add_child(rect)
	
	##设置种族面板
	var choosen_faction_home:Array[Enums.PlanetType]
	for id in gamestate._players:
		var player = gamestate.get_player(id)
		if player.faction != Enums.FactionType.NONE:
			choosen_faction_home.append(player.get_faction().get_home_planet())
	
	for value in Enums.FactionType.values():
		if value == m_faction_array.size():
			return
		m_faction_array[value].set_disabled(choosen_faction_home.has(ConfigLoader.get_faction_config(value).get_home_planet()))


func _on_button_超星_button_down() -> void:
	choose_faction.emit(Enums.FactionType.NEVLAS)
	pass # Replace with function body.

func _on_button_伊塔_button_down() -> void:
	choose_faction.emit(Enums.FactionType.ITARS)
	pass # Replace with function body.

func _on_button_人类_button_down() -> void:
	choose_faction.emit(Enums.FactionType.TERRANS)
	pass # Replace with function body.

func _on_button_海豚_button_down() -> void:
	choose_faction.emit(Enums.FactionType.LANTIDS)
	pass # Replace with function body.

func _on_button_火鸡_button_down() -> void:
	choose_faction.emit(Enums.FactionType.HADSCH_HALLAS)
	pass # Replace with function body.

func _on_button_蜂人_button_down() -> void:
	choose_faction.emit(Enums.FactionType.IVITS)
	pass # Replace with function body.

func _on_button_精矿_button_down() -> void:
	choose_faction.emit(Enums.FactionType.GEODENS)
	pass # Replace with function body.

func _on_button_火人_button_down() -> void:
	choose_faction.emit(Enums.FactionType.BAL_TAKS)
	pass # Replace with function body.

func _on_button_异空_button_down() -> void:
	choose_faction.emit(Enums.FactionType.XENOS)
	pass # Replace with function body.

func _on_button_格伦_button_down() -> void:
	choose_faction.emit(Enums.FactionType.GLEENS)
	pass # Replace with function body.

func _on_button_大使_button_down() -> void:
	choose_faction.emit(Enums.FactionType.AMBAS)
	pass # Replace with function body.

func _on_button_利爪_button_down() -> void:
	choose_faction.emit(Enums.FactionType.TAKLONS)
	pass # Replace with function body.

func _on_button_章鱼_button_down() -> void:
	choose_faction.emit(Enums.FactionType.FIRAKS)
	pass # Replace with function body.

func _on_button_机器_button_down() -> void:
	choose_faction.emit(Enums.FactionType.BESCODS)
	pass # Replace with function body.

func _on_button_女王_button_down() -> void:
	choose_faction.emit(Enums.FactionType.DARKANIANS)
	pass # Replace with function body.

func _on_button_智械_button_down() -> void:
	choose_faction.emit(Enums.FactionType.TINKEROIDS)
	pass # Replace with function body.

func _on_button_主角_button_down() -> void:
	choose_faction.emit(Enums.FactionType.MOWEYDS)
	pass # Replace with function body.

func _on_button_巨人_button_down() -> void:
	choose_faction.emit(Enums.FactionType.SPACE_GIANTS)
	pass # Replace with function body.


func _on_button_close_button_down() -> void:
	self.hide()
