class_name RequestPopup
extends Control

signal request_solve(type:BaseRequestWindow.RequestPanelType,decision:Dictionary)##type:BaseRequestWindow.RequestPanelType
@onready var request_panel: Panel = $MarginContainer/Panel

var current_request_type:BaseRequestWindow.RequestPanelType

const PANEL_MAP:Dictionary[BaseRequestWindow.RequestPanelType,PackedScene] = {
	BaseRequestWindow.RequestPanelType.PASSIVE_CHARGE:preload("res://Pro/Scenes/UIManager/window/passive_charge_window.tscn"),
	BaseRequestWindow.RequestPanelType.POWER_INCOME:preload("res://Pro/Scenes/UIManager/window/power_income_window.tscn"),
	BaseRequestWindow.RequestPanelType.GAIA_TECH_TILE:preload("res://Pro/Scenes/UIManager/window/gaia_gain_tech_tile_window.tscn"),
	BaseRequestWindow.RequestPanelType.GAIA_RESOURCE:preload("res://Pro/Scenes/UIManager/window/gaia_gain_resource_window.tscn"),
	BaseRequestWindow.RequestPanelType.CHOOSE_ACTION:preload("res://Pro/Scenes/UIManager/window/choose_action_window.tscn"),
	BaseRequestWindow.RequestPanelType.SPECIAL_PASSIVE_CHARGE:preload("res://Pro/Scenes/UIManager/window/special_passive_charge_window.tscn"),
	BaseRequestWindow.RequestPanelType.SPECIAL_POWER_SPEND:preload("res://Pro/Scenes/UIManager/window/special_power_spend_window.tscn")
}

func show_request(task:Dictionary)->BaseRequestWindow:
	self.show()
	var type = task["type"]
	current_request_type = type
	for child in request_panel.get_children():
		child.queue_free()

	if PANEL_MAP.has(type):
		var panel_instance = PANEL_MAP[type].instantiate() as BaseRequestWindow	
		request_panel.add_child(panel_instance)
		panel_instance.decision_made.connect(_on_decision_made)
		panel_instance.set_up(task)
		
		
		return panel_instance
	return null
func _on_decision_made(decision:Dictionary):
	self.hide()
	request_solve.emit(current_request_type,decision)
	
