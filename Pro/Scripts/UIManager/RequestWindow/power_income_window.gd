class_name PowerIncomeWindow
extends BaseRequestWindow

const POWER_CHARGE = preload("res://Pro/Scenes/Tools/power_charge_button.tscn")
const POWER1_GAIN = preload("res://Pro/Scenes/Tools/power1_gain_button.tscn")
const POWER3_GAIN = preload("res://Pro/Scenes/Tools/power3_gain_button.tscn")
@onready var origin: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/origin
@onready var order: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/order
var selected_order:Array[int]
var order_size:int

func set_up(task_context:Dictionary):
	var power = task_context["power"]
	order_size = power.size()
	for i in power.size():
		var type = power[i][0]
		var num = power[i][1]

		if type == Enums.IncomeType.CHARGE_POWER:
			var button = POWER_CHARGE.instantiate() as TextureButton
			button.button_down.connect(func():_on_button_clicked(button,i))
			button.number = str(num)
			origin.add_child(button)
			
		elif type == Enums.IncomeType.GAIN_POWER3:
			var button = POWER3_GAIN.instantiate() as TextureButton
			button.button_down.connect(func():_on_button_clicked(button,i))
			button.number = "+"+str(num)
			origin.add_child(button)
			
		else:
			var button = POWER1_GAIN.instantiate() as TextureButton
			button.button_down.connect(func():_on_button_clicked(button,i))
			button.number = "+"+str(num)
			origin.add_child(button)
			
func _on_button_clicked(button:TextureButton,num:int):
	if button.get_parent()== origin:
		origin.remove_child(button)
		order.add_child(button)
		selected_order.append(num)
	elif button.get_parent()== order:
		order.remove_child(button)
		origin.add_child(button)
		selected_order.erase(num)
		
func _on_button_yes_button_down() -> void:
	if selected_order.size()== order_size:
		decision_made.emit({"order":selected_order})
