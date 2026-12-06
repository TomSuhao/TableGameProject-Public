class_name PlayerAgent
extends Node

#========信号============
signal confirm_command(cmd:BaseCommand)#提交各GameController指令
#========核心属性==========
var player_id:int
var gamestate:GameState
var target_coords:Vector2i
var is_my_turn_active:bool = false
#========虚函数=============
func _ready() -> void:
	Events.game_state_updated.connect(_on_game_state_updated)
#=========核心函数========
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	##判断回合类型，和现在的玩家
	##只有刚轮到我和刚结束回合才调用
	var should_my_turn = game.get_current_player_id() == player_id and not game._round_state.is_phase_triggered
	var should_my_request = not game.get_player_pending_requests(player_id).is_empty() and game._round_state.is_phase_triggered
	var should_act_now = should_my_turn or should_my_request
	if should_act_now and not is_my_turn_active:
		is_my_turn_active = true
		_start_turn()
	elif not should_act_now and is_my_turn_active:
		is_my_turn_active = false
		_end_turn()
	
func _start_turn():pass
func _end_turn():pass
