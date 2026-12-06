class_name RecordUI
extends Control

@onready var rich_text_label: RichTextLabel = $MarginContainer/Panel/MarginContainer/RichTextLabel

var window_type = UIManager.WindowType.RECORD

func _on_action_logged(msg:String):
	if msg == "":
		return
	rich_text_label.append_text(msg+"\n")
	rich_text_label.scroll_to_line(rich_text_label.get_line_count()-1)

func _on_full_syne_update(game:GameState,cmds:Array[Dictionary]):
	rich_text_label.clear()
	for cmd_dict in cmds:
		var cmd = CommandFactory.create_from_dict(cmd_dict)
		var msg = cmd.get_log_message(game)
		if msg != "":
			rich_text_label.append_text(msg+"\n")
	rich_text_label.scroll_to_line(rich_text_label.get_line_count()-1)


func _on_button_close_button_down() -> void:
	self.hide()
