class_name BaseRequestWindow
extends Control

signal decision_made(decision_dict:Dictionary)

enum RequestPanelType{
	PASSIVE_CHARGE,
	POWER_INCOME,
	GAIA_TECH_TILE,
	GAIA_RESOURCE,
	CHOOSE_ACTION,
	FEDERATIONS,
	SPECIAL_PASSIVE_CHARGE,
	SPECIAL_POWER_SPEND
}

func set_up(task_context:Dictionary):pass
