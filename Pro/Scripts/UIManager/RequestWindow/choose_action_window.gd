class_name ChooseActionWindow
extends BaseRequestWindow

@onready var button_yes: Button = $MarginContainer/Panel/MarginContainer/VBoxContainer/Button/Button_yes
@onready var actions: HBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/actions

var select_action:Enums.ActionType

func set_up(task_context:Dictionary):
	var action_arrya = task_context["action"]
	for action in action_arrya:
		var button = Button.new()
		button.set_custom_minimum_size(Vector2(50,50))
		button.icon = ConfigLoader.get_action_config(action).icon
		button.expand_icon = true
		button.button_down.connect(func():_on_button_clicked(action))
		actions.add_child(button)
func _on_button_clicked(type:Enums.ActionType):
	select_action = type
	button_yes.set_disabled(false)
func _on_button_yes_button_down() -> void:
	decision_made.emit({"type":select_action})
