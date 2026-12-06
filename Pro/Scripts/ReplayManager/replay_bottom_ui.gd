class_name ReplayBottomUI
extends Control

signal jump_to(index:int)
signal step_forward
signal step_backward



func _on_step_forward_button_down() -> void:
	step_forward.emit()

func _on_jump_to_0_button_down() -> void:
	jump_to.emit(0)

func _on_jump_to_1_button_down() -> void:
	jump_to.emit(1)

func _on_jump_to_2_button_down() -> void:
	jump_to.emit(2)

func _on_jump_to_3_button_down() -> void:
	jump_to.emit(3)

func _on_jump_to_4_button_down() -> void:
	jump_to.emit(4)

func _on_jump_to_5_button_down() -> void:
	jump_to.emit(5)

func _on_jump_to_6_button_down() -> void:
	jump_to.emit(6)

func _on_jump_to_7_button_down() -> void:
	jump_to.emit(7)

func _on_step_backward_button_down() -> void:
	step_backward.emit()
