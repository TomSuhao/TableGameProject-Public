class_name ReplayManager
extends Node

signal command_execute(command:BaseCommand,state_before:GameState,state_after:GameState,source:String)
signal action_logged(msg:String)
signal full_sync_update(game:GameState,cmds:Array[Dictionary])##game:GameState

var gamestate:GameState = GameState.new()
var snapshots:Dictionary[int,ReplayState]##保存关键节点的快照0-7,0选完种族结束，1-6回合开始，7游戏结束
var command_history:Array[Dictionary]
var current_index:int#记录指令标记
var initial_state_dict:Dictionary
func _ready() -> void:
	Events.load_game.connect(_load_replay)
	Events.save_game.connect(_save_replay)
##初始化录像，记录关键节点。
func setup_replay(initial_state:GameState,cmd_history:Array[Dictionary]):
	var temp_state = initial_state.duplicate(true)
	var temp_round = 0
	snapshots.clear()
	for i in cmd_history.size():
		var cmd_dict = command_history[i]
		var cmd = CommandFactory.create_from_dict(cmd_dict)
		cmd.execute(temp_state)
		PhaseSystem.check_and_advance_phase(temp_state)
		if temp_state.current_game_phase == GameState.GamePhaseType.CHOOSE_FACTION and temp_round == 0:
			var replay = ReplayState.new()
			replay.command_index = i
			replay.replay_state = temp_state.duplicate(true)
			temp_round = 1
			snapshots[0] = replay
		elif temp_state._round_state.current_round == temp_round and temp_state.current_game_phase == GameState.GamePhaseType.GAME_ROUND:
			var replay = ReplayState.new()
			replay.command_index = i
			replay.replay_state = temp_state.duplicate(true)
			snapshots[temp_round] = replay
			temp_round +=1
		elif temp_state.current_game_phase == GameState.GamePhaseType.GAME_END:
			var replay = ReplayState.new()
			replay.command_index = i
			replay.replay_state = temp_state.duplicate(true)
			snapshots[7] = replay
##下一动
func _on_step_forward():
	if current_index+1<command_history.size():
		current_index += 1
		var cmd_dict = command_history[current_index]
		var cmd = CommandFactory.create_from_dict(cmd_dict)
		var state_before = gamestate.duplicate(true)
		cmd.execute(gamestate)
		action_logged.emit(cmd.get_log_message(gamestate))
		PhaseSystem.check_and_advance_phase(gamestate)
		gamestate._sequence_id = current_index
		command_execute.emit(cmd,state_before,gamestate,"replay_manager")
func _on_step_backward():
	if current_index>0:
		current_index -= 1
		var temp_state = GameState.new()
		temp_state.from_dict(initial_state_dict.duplicate(true))
		for i in current_index+1:
			var cmd_dict = command_history[i]
			var cmd = CommandFactory.create_from_dict(cmd_dict)
			cmd.execute(temp_state)
			PhaseSystem.check_and_advance_phase(temp_state)
		gamestate = temp_state
		gamestate._sequence_id = current_index
		var cmd_history:Array[Dictionary]
		cmd_history = command_history.slice(0,current_index+1)
		Events.game_state_updated.emit(gamestate,"full_sync")
		full_sync_update.emit(gamestate,cmd_history)
func _on_jump_to(index:int):
	if not snapshots.has(index):
		return
	gamestate = snapshots[index].replay_state.duplicate(true)
	var cmd_history:Array[Dictionary]
	cmd_history = command_history.slice(0,snapshots[index].command_index+1)
	current_index = snapshots[index].command_index
	PhaseSystem.check_and_advance_phase(gamestate)
	gamestate._sequence_id = current_index
	Events.game_state_updated.emit(gamestate,"full_sync")
	full_sync_update.emit(gamestate,cmd_history)
func _load_replay(save_name:String):
	var save_data = SaveManager.load_game(save_name,SaveManager.SaveMode.REPLAY)
	if save_data.is_empty():
		return
	SessionData.player_id = -1
	gamestate.from_dict(save_data["initial_state"])
	initial_state_dict = save_data["initial_state"]
	command_history = save_data["command_history"]
	PhaseSystem.check_and_advance_phase(gamestate)
	setup_replay(gamestate,command_history)
	_on_jump_to(0)
func _save_replay():
	var save_name = ("auto_save_turn_"+Time.get_datetime_string_from_system().replace(":","_").replace("-","")+"_"+
	str(gamestate.current_game_phase)+"_"+str(gamestate._round_state.current_round)+"_"+str(gamestate._sequence_id))
	var cmd_history:Array[Dictionary]
	cmd_history = command_history.slice(0,current_index+1)
	SaveManager.save_game(save_name,initial_state_dict,cmd_history,gamestate,SaveManager.SaveMode.SAVE)
class ReplayState:
	var command_index:int
	var replay_state:GameState
