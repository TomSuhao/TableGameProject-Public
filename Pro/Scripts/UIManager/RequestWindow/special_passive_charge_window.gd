class_name SpecialPassiveChargeWindow
extends BaseRequestWindow

const POWER_CHARGE = preload("res://Pro/Scenes/Tools/power_charge_button.tscn")
const VP_COST = preload("res://Pro/Scenes/Tools/vp_gain_texture.tscn")
const POWER_GAIN = preload("res://Pro/Scenes/Tools/power1_gain_button.tscn")

@onready var charge_first_container: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/HBoxContainer/charge_first_container
@onready var gain_first_container: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/HBoxContainer/gain_first_container
@onready var button_charge_first: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Button/Button_charge_first

func set_up(task_context:Dictionary):
	var charge_first = task_context["num"][0]
	var gain_first = task_context["num"][1]
	var player = task_context["player"]
	charge_first = mini(charge_first,ResourceSystem.calculate_power_charge_capacity(player))
	charge_first = mini(charge_first,player.get_resource_count(Enums.ResourceType.VP)+1)
	gain_first = mini(gain_first,ResourceSystem.calculate_power_charge_capacity(player)+2)
	gain_first = mini(gain_first,player.get_resource_count(Enums.ResourceType.VP)+1)
	##先吸魔情况
	var power_charge_1 = POWER_CHARGE.instantiate()
	var power_gain_1 = POWER_GAIN.instantiate()
	power_charge_1.number = str(charge_first)
	power_gain_1.number = "1"
	charge_first_container.add_child(power_charge_1)
	charge_first_container.add_child(power_gain_1)
	if charge_first>1:
		var vp_cost = VP_COST.instantiate()
		vp_cost.number = str(-charge_first+1)
		charge_first_container.add_child(vp_cost)
	if charge_first == 0:
		button_charge_first.disabled = true
	##先拿豆
	var power_charge_2 = POWER_CHARGE.instantiate()
	var power_gain_2 = POWER_GAIN.instantiate()
	power_charge_2.number = str(gain_first)
	power_gain_2.number = "1"
	gain_first_container.add_child(power_gain_2)
	gain_first_container.add_child(power_charge_2)
	
	if gain_first>1:
		var vp_cost = VP_COST.instantiate()
		vp_cost.number = str(-gain_first+1)
		gain_first_container.add_child(vp_cost)

func _on_button_no_button_down() -> void:
	decision_made.emit({
		"accept":false,
		"order":true
		})


func _on_button_charge_first_button_down() -> void:
	decision_made.emit({
		"accept":true,
		"order":true
		})


func _on_button_gain_first_button_down() -> void:
	decision_made.emit({
		"accept":true,
		"order":false
		})
