class_name SaveUI
extends Control

@onready var item_list: ItemList = $MarginContainer/Panel/MarginContainer/ItemList


func _ready() -> void:
	_refresh_save_list()

func _refresh_save_list():
	item_list.clear()
	var save_files
	if SessionData.current_mode == SessionData.GameMode.REPLAY:
		save_files = SaveManager.get_save_list(SaveManager.SaveMode.REPLAY)
	else:
		save_files = SaveManager.get_save_list(SaveManager.SaveMode.SAVE)
	for file in save_files:
		item_list.add_item(file)


func _on_item_list_item_activated(index: int) -> void:
	var save_name = item_list.get_item_text(index)
	Events.load_game.emit(save_name)

func _on_item_list_item_clicked(index: int, at_position: Vector2, mouse_button_index: int) -> void:
	if OS.has_feature("web") and SessionData.game_ui_type != SessionData.UIType.PC:
		_on_item_list_item_activated(index)

func _on_button_close_button_down() -> void:
	self.hide()


func _on_button_clear_button_down() -> void:
	if SessionData.current_mode == SessionData.GameMode.REPLAY:
		SaveManager.clear_save_file(SaveManager.SaveMode.REPLAY)
	else:
		SaveManager.clear_save_file(SaveManager.SaveMode.SAVE)
	_refresh_save_list()
