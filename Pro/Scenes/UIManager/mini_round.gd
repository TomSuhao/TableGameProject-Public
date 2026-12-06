class_name MiniRound
extends Panel


@onready var final_1: Button = $VBoxContainer/HBoxContainer3/final1
@onready var final_2: Button = $VBoxContainer/HBoxContainer3/final2
@onready var round_1: Button = $VBoxContainer/HBoxContainer/round1
@onready var round_2: Button = $VBoxContainer/HBoxContainer/round2
@onready var round_3: Button = $VBoxContainer/HBoxContainer/round3
@onready var round_4: Button = $VBoxContainer/HBoxContainer2/round4
@onready var round_5: Button = $VBoxContainer/HBoxContainer2/round5
@onready var round_6: Button = $VBoxContainer/HBoxContainer2/round6

var m_round_array:Array[Button]
var m_final_array:Array[Button]
var gamestate :GameState
func _ready() -> void:
	m_round_array = [round_1,round_2,round_3,round_4,round_5,round_6,]
	m_final_array = [final_1,final_2]


func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	_on_mini_round_update()

func _on_mini_round_update():
	var game_round = gamestate._round_state
	for i in game_round._round_scoring_random.size():
		var type = game_round._round_scoring_random[i]
		m_round_array[i].icon = ConfigLoader.get_round_scoring_config(type).icon
		if gamestate.current_game_phase == GameState.GamePhaseType.GAME_END:
			continue
		if game_round.current_round>i+1:
			m_round_array[i].icon = ConfigLoader.get_round_scoring_config(type).icon_back
	
	for i in game_round._final_scoring_random.size():
		var type = game_round._final_scoring_random[i]
		m_final_array[i].icon = ConfigLoader.get_final_scoring_config(type).icon
