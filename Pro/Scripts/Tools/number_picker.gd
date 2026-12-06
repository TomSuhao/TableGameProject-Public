class_name NumberPicker
extends HBoxContainer

signal value_change(value:int)

@export var min_value:int = 0
@export var max_value:int = 20
@export var step:int = 1
@export var start_value:int = 0

@onready var minus: Button = $minus
@onready var num: Label = $num
@onready var plus: Button = $plus

var current_value:int = 0
func _ready() -> void:
	current_value = start_value
	update_display()

func set_value(value:int):
	var new_value = clampi(value,min_value,max_value)
	if current_value != new_value:
		current_value = new_value
		update_display()
		value_change.emit(current_value)
	
func update_display():
	num.text = str(current_value)
	minus.disabled = current_value<=min_value
	plus.disabled = current_value>= max_value


func _on_minus_button_down() -> void:
	set_value(current_value - step)


func _on_plus_button_down() -> void:
	set_value(current_value + step)
