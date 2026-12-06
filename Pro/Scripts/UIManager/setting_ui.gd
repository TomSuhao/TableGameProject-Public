class_name SettingUI
extends Control

@onready var version: Label = $MarginContainer/Panel/MarginContainer/VBoxContainer/version


func _ready() -> void:
	version.text =  "版本号: " + str(SaveManager.load_local_version())


func _on_button_close_button_down() -> void:
	self.hide()


func _on_button_window_button_down() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_button_windwo_fullscreen_button_down() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_button_fullscreen_button_down() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
