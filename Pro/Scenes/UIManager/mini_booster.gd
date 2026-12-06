class_name MiniBooster
extends Panel

signal booster_selected(type:Enums.BoosterType)

@onready var container1: HBoxContainer = $VBoxContainer/HBoxContainer
@onready var container2: HBoxContainer = $VBoxContainer/HBoxContainer2

var gamestate:GameState




func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	_on_mini_booster_update()

func _on_mini_booster_update():
	for child in container1.get_children():
		child.queue_free()
		container1.remove_child(child)
	for child in container2.get_children():
		child.queue_free()
		container2.remove_child(child)
	var count_num:int = 0
	for booster in gamestate._round_state.boosters:
		if gamestate._round_state.boosters[booster]:
			var button = Button.new()
			button.icon = ConfigLoader.get_booster_config(booster).icon
			button.expand_icon = true
			button.button_down.connect(func():booster_selected.emit(booster))
			if count_num <4:
				container1.add_child(button)
			else:
				container2.add_child(button)
			count_num += 1
			
			button.set_custom_minimum_size(Vector2(42,108))
			
	
