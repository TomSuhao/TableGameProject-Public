class_name ScoreUI
extends Control

@onready var player_1: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/player1
@onready var player_2: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/player2
@onready var player_3: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/player3
@onready var player_4: VBoxContainer = $MarginContainer/Panel/MarginContainer/VBoxContainer/player4

var window_type = UIManager.WindowType.SCORE
var gamestate:GameState
var m_players:Array[VBoxContainer]
func _ready() -> void:
	m_players = [player_1,player_2,player_3,player_4]

	
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	on_score_board_update()

func on_score_board_update():
	for container in m_players:
		for child in container.get_children():
			child.queue_free()
	
	#设置玩家分数
	var player_num:int = 0
	
	for id in gamestate._players:
		var player = gamestate.get_player(id)
		var rect = TextureRect.new()
		rect.set_custom_minimum_size(Vector2(50,45))
		rect.texture = gamestate.get_player(id).get_faction().icon
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		m_players[player_num].add_child(rect)
		var total_score:int = 0
		for value in Enums.ScoringType.values():
			var label = Label.new()
			label.set_custom_minimum_size(Vector2(100,45))
			label.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
			label.set_vertical_alignment(VERTICAL_ALIGNMENT_CENTER)
			m_players[player_num].add_child(label)
			var score:int = player.score_breakdown[value]
			if value == Enums.ScoringType.RESEARCH_LEVEL:
				score = ScoreSystem.calculate_research_level_score(player)
			elif value == Enums.ScoringType.REMAINING_RESOURCE:
				score = ScoreSystem.calculate_remaining_resource_score(player)
			elif value == Enums.ScoringType.FINAL_SCORE:
				score = ScoreSystem.calculate_final_score(player,gamestate)
			label.text = str(score)
			total_score += score
		
		var total_label = Label.new()
		total_label.set_custom_minimum_size(Vector2(100,45))
		total_label.set_horizontal_alignment(HORIZONTAL_ALIGNMENT_CENTER)
		total_label.set_vertical_alignment(VERTICAL_ALIGNMENT_CENTER)
		m_players[player_num].add_child(total_label)
		total_label.text = str(total_score)
		player_num += 1
	


func _on_button_close_button_down() -> void:
	self.hide()
