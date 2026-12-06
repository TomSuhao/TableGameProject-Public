class_name PassiveChargeWindow
extends BaseRequestWindow

const POWER_CHARGE = preload("res://Pro/Scenes/Tools/power_charge_button.tscn")
const VP_COST = preload("res://Pro/Scenes/Tools/vp_gain_texture.tscn")
@onready var container: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/HBoxContainer

func set_up(task_context:Dictionary):
	var power = task_context["power"]
	var power_charge = POWER_CHARGE.instantiate()
	var player = task_context["player"]
	power = mini(power,ResourceSystem.calculate_power_charge_capacity(player))
	power = mini(power,player.get_resource_count(Enums.ResourceType.VP)+1)
	if power<=1:
		if power !=1 or player.get_faction().faction_type != Enums.FactionType.ITARS:
			decision_made.emit({"accept":true})
	power_charge.number = str(power)
	container.add_child(power_charge)
	if power>1:
		var vp_cost = VP_COST.instantiate()
		vp_cost.number = str(-power+1)
		container.add_child(vp_cost)

func _on_button_yes_button_down() -> void:
	decision_made.emit({"accept":true})

func _on_button_no_button_down() -> void:
	decision_made.emit({"accept":false})
