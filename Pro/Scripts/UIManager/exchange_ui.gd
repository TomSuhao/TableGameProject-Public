class_name ExchangeUI
extends Control
signal exchange(id:int,times:int)

@onready var exchange_1: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Exchange1
@onready var exchange_2: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Exchange2
@onready var exchange_3: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/Exchange3
@onready var num: Label = $MarginContainer/Panel/MarginContainer/VBoxContainer/Count/num
@onready var minus: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Count/minus
@onready var plus: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Count/plus

var gamestate:GameState
var window_type = UIManager.WindowType.EXCHANGE
var m_exchange_array : Array[Button]
var m_num:int = 1
const max_num = 20
const min_num = 1
func _ready() -> void:
	update_display()
	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_exchange_board_update()

func on_exchange_board_update():
	for child in exchange_1.get_children():
		child.queue_free()
	for child in exchange_2.get_children():
		child.queue_free()
	for child in exchange_3.get_children():
		child.queue_free()
	if SessionData.player_id == -1:
		return
	var player = gamestate.get_player(SessionData.player_id)
	var count_num:int = 0
	for id in player.exchanges:
		var button = Button.new()
		button.icon = ConfigLoader.get_exchange_config(id).icon
		button.expand_icon = true
		button.set_custom_minimum_size(Vector2(100,100))
		if count_num <6:
			exchange_1.add_child(button)
		elif count_num<12:
			exchange_2.add_child(button)
		else:
			exchange_3.add_child(button)
		count_num += 1
		button.button_down.connect(func():exchange.emit(id,m_num))
	
func set_exchange_disabled(disaebld:bool):
	for button in m_exchange_array:
		button.set_disabled(disaebld)

func refresh():
	set_value(1)

func _on_plus_button_down() -> void:
	set_value(m_num + 1)

func _on_minus_button_down() -> void:
	set_value(m_num - 1)

func set_value(value:int):
	var new_value = clampi(value,min_num,max_num)
	if m_num != new_value:
		m_num = new_value
		update_display()
func update_display():
	num.text = str(m_num)
	minus.disabled = m_num <= min_num
	plus.disabled = m_num>= max_num

func _on_exchange(id: int, times: int) -> void:
	refresh.call_deferred()


func _on_button_close_button_down() -> void:
	self.hide()
