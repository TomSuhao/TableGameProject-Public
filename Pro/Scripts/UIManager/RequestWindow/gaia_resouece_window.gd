class_name GaiaResourceWindow
extends BaseRequestWindow

@onready var button_yes: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Button/Button_yes

@onready var c_num: NumberPicker = $MarginContainer/Panel/MarginContainer/VBoxContainer/num/c_num
@onready var o_num: NumberPicker = $MarginContainer/Panel/MarginContainer/VBoxContainer/num/o_num
@onready var k_num: NumberPicker = $MarginContainer/Panel/MarginContainer/VBoxContainer/num/k_num
@onready var q_num: NumberPicker = $MarginContainer/Panel/MarginContainer/VBoxContainer/num/q_num

@onready var label: Label = $MarginContainer/Panel/MarginContainer/VBoxContainer/Button/Label

var total_num:int

func set_up(task_context:Dictionary):
	total_num = task_context["power"]
	label.text = "共计能量: " + str(total_num)
	
func _on_button_yes_button_down() -> void:
	if c_num.current_value+o_num.current_value*3+k_num.current_value*4+q_num.current_value*4 == total_num:
		decision_made.emit({"exchange":{
			Enums.IncomeType.GAIN_CREDITS:c_num.current_value,
			Enums.IncomeType.GAIN_ORE:o_num.current_value,
			Enums.IncomeType.GAIN_KNOWLEDGE:k_num.current_value,
			Enums.IncomeType.GAIN_QIC:q_num.current_value,
		}})
