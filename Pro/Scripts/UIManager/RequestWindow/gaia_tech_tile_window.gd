class_name GaiaTechTileWindow
extends BaseRequestWindow


@onready var description: Label = $MarginContainer/Panel/MarginContainer/VBoxContainer/Description
@onready var spin_box: SpinBox = $MarginContainer/Panel/MarginContainer/VBoxContainer/SpinBox

func set_up(task_context:Dictionary):
	description.text = "获取科技板数量"
	spin_box.max_value = task_context["num"]

func _on_button_yes_button_down() -> void:
	decision_made.emit({"num":spin_box.value})
