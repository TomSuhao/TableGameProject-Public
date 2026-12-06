##把控游戏流程，检查和切换游戏状态，处理和广播cmd
class_name GameController
extends Node
##注意:为了不更改信号总线的信号，之后GameController与UIManager的信号在main中连接
##等下次大更新的时候再考虑改信号总线
#==========信号==============
signal command_execute(command:BaseCommand,state_before:GameState,state_after:GameState,source:String)
signal local_agent_created(agent:LocalPlayerAgent)
signal action_logged(msg:String)
signal full_sync_update(game:GameState,cmds:Array[Dictionary])##game:GameState

#==========核心属性============
var gamestate:GameState
var agents:Dictionary[int,PlayerAgent]
var initial_state_dict:Dictionary
var command_history:Array[Dictionary]
var last_state:GameState
var room_id:int
#var room_peers:Array[int]
#============虚函数==============
func _ready() -> void:
	if OS.has_feature("dedicated_server") or DisplayServer.get_name() == "headless":
		return
	MultiplayerManager.command_received_from_client.connect(_on_command_received_as_host)
	MultiplayerManager.full_sync_request_from_client.connect(_on_received_sync_request_as_host)
	MultiplayerManager.command_broadcasted_from_host.connect(_on_broadcast_command_received_as_client)
	MultiplayerManager.full_sync_received_from_host.connect(_on_apply_full_sync_as_client)
	MultiplayerManager.save_data_received_from_host.connect(_on_apply_save_data_as_client)
	MultiplayerManager.host_disconnect.connect(_on_host_disconnect)
	MultiplayerManager.player_choose_seat.connect(_on_received_seat)
	Events.save_game.connect(handle_save_request)
	Events.load_game.connect(handle_load_request)
	var auto_save_timer = Timer.new()
	auto_save_timer.wait_time = 120
	auto_save_timer.autostart = true
	auto_save_timer.timeout.connect(auto_save)
	add_child(auto_save_timer)
#==============核心函数=====================
func add_agent(agent:PlayerAgent):
	self.add_child(agent)
	agents[agent.player_id] = agent
	agent.confirm_command.connect(_on_agent_command_received)
	agent.gamestate = gamestate
	if agent is LocalPlayerAgent:
		local_agent_created.emit(agent)
	if agent is MCTSAgent:
		agent = agent as MCTSAgent
		agent.think_again.connect(_on_think_again)
func send_sync_to_clients():
	var sync_dict = _package_sync()
	if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
		MultiplayerManager.send_full_sync_to_clients(sync_dict,ServerManager.active_room[room_id].peer_to_player.keys())
	else:
		MultiplayerManager.send_full_sync_to_clients(sync_dict)
func handle_save_request():
	var save_name = ("auto_save_turn_"+Time.get_datetime_string_from_system().replace(":","_").replace("-","")+"_"+
		str(gamestate.current_game_phase)+"_"+str(gamestate._round_state.current_round)+"_"+str(gamestate._sequence_id))
	if gamestate.current_game_phase == GameState.GamePhaseType.GAME_END:
		SaveManager.save_game(save_name,initial_state_dict,command_history,gamestate,SaveManager.SaveMode.REPLAY)
	else:
		SaveManager.save_game(save_name,initial_state_dict,command_history,gamestate,SaveManager.SaveMode.SAVE)
func handle_load_request(save_name:String):
	var save_data = SaveManager.load_game(save_name,SaveManager.SaveMode.SAVE)
	if save_data.is_empty():
		return
	if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
		ServerManager.request_load_game.rpc_id(1,var_to_bytes(save_data))
		return
	elif not multiplayer.is_server():
		return
	MultiplayerManager.send_save_data_to_clients(var_to_bytes(save_data))
	
	SessionData.player_id = -1
	gamestate.from_dict(save_data["latest_state"])
	initial_state_dict = save_data["initial_state"]
	command_history = save_data["command_history"]
	#gamestate.from_dict(initial_state_dict.duplicate(true))
	#for i in 116:
		#CommandFactory.create_from_dict(command_history[i]).execute(gamestate)
		#PhaseSystem.check_and_advance_phase(gamestate)
	for id in agents:
		agents[id].queue_free()
	agents.clear()
	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit(gamestate,"full_sync")
	full_sync_update.emit(gamestate,command_history)
func server_load_game(save_bytes:PackedByteArray):
	var save_data = bytes_to_var(save_bytes)
	gamestate.from_dict(save_data["latest_state"])
	initial_state_dict = save_data["initial_state"]
	command_history = save_data["command_history"]
	PhaseSystem.check_and_advance_phase(gamestate)
func on_undo_player():
	if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
		ServerManager.request_undo.rpc_id(1)
		return
	if last_state == null or not multiplayer.is_server():
		return
	gamestate = last_state
	last_state = null
	while command_history.size()>0 and CommandFactory.create_from_dict(command_history.back()).is_ignore_undo():
		command_history.pop_back()
	command_history.pop_back()
	send_sync_to_clients()
	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit(gamestate,"full_sync")
	full_sync_update.emit(gamestate,command_history)
func auto_save():
	if multiplayer.is_server():
		var save_name = "AUTO_SAVE"
		SaveManager.save_game(save_name,initial_state_dict,command_history,gamestate,SaveManager.SaveMode.SAVE)
##===============ai测试=======================
func _on_ai_start():
	return
	for id in agents:
		agents[id].queue_free()
	agents.clear()
	for id in gamestate._players:
		var agent = MCTSAgent.new(id,AIGenome.new())
		add_agent(agent)
	SessionData.player_id = -1
	SessionData.current_mode = SessionData.GameMode.TEST
	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit.call_deferred(gamestate,"gamecontroller")
func _on_think_again():
	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit.call_deferred(gamestate,"gamecontroller")
#-------------内部函数-----------------
#把指令发送给主机
func _on_agent_command_received(cmd:BaseCommand):
	if cmd.validate(gamestate):
		MultiplayerManager.send_command_to_host(cmd.to_dict())
	else:
		print(BaseCommand.CommandType.keys()[cmd.command_type]," 指令本地验证失败")
		Events.game_state_updated.emit(gamestate,"gamecontroller")
func _on_agent_request_refresh():
	MultiplayerManager.request_full_sync()
func _package_sync()->Dictionary:
	var data:Dictionary
	data["initial_state"] = var_to_bytes(initial_state_dict)
	data["command_history"] = var_to_bytes(command_history)
	data["latest_state"] = gamestate.serialize_full_state()
	return data
#----------主机端逻辑-----------------
##主机收到别人发来的指令
func _on_command_received_as_host(cmd_dict:Dictionary,sender_id:int):
	if not multiplayer.is_server():
		return
	var cmd = CommandFactory.create_from_dict(cmd_dict)
	#验证合法性
	if cmd.validate(gamestate):
		var state_before = gamestate.duplicate(true)
		if not cmd.is_ignore_undo():
			last_state = gamestate.duplicate(true)
		cmd.execute(gamestate)
		#赋值序号id
		cmd_dict["sequence_id"] = gamestate._sequence_id
		gamestate._sequence_id += 1
		command_history.append(cmd_dict)
		action_logged.emit(cmd.get_log_message(gamestate))
		#查询否要切换状态
		PhaseSystem.check_and_advance_phase(gamestate)
		#发送游戏状态改变信号,所有引用gamestate的模块都需要更新一次应用，保证源头一致
		command_execute.emit(cmd,state_before,gamestate,"gamecontroller")
		#Events.game_state_updated.emit.call_deferred(gamestate,"gamecontroller")
		#广播给网络模块
		if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
			MultiplayerManager.broadcast_command_to_clients(cmd_dict,ServerManager.active_room[room_id].peer_to_player.keys())
		else:
			MultiplayerManager.broadcast_command_to_clients(cmd_dict)
		
		if gamestate.current_game_phase == GameState.GamePhaseType.GAME_END and SessionData.current_mode == SessionData.GameMode.ONLINE:
			TelemetryManager.on_game_end(gamestate)
	else:
		print(BaseCommand.CommandType.keys()[cmd.command_type]," 主机收到非法指令 ",sender_id)
		

func _on_received_sync_request_as_host(client_id:int):
	var sync_dict = _package_sync()
	MultiplayerManager.send_full_sync_to_client(sync_dict,client_id)

#---------------客户端逻辑----------------
##客户端收到主机发来的指令
func _on_broadcast_command_received_as_client(cmd_dict:Dictionary):
	var cmd = CommandFactory.create_from_dict(cmd_dict)
	#检查序号id是否一致
	var host_seq_id = cmd_dict["sequence_id"]
	var expect_id = gamestate._sequence_id
	if host_seq_id > expect_id:
		print(host_seq_id," ",BaseCommand.CommandType.keys()[cmd.command_type]," 客户端收到指令序号不正确,期待序号:",expect_id)
		MultiplayerManager.request_full_sync()
		return
	elif host_seq_id < expect_id:
		print(host_seq_id," ",BaseCommand.CommandType.keys()[cmd.command_type]," 客户端收到过期指令")
		return 
	var state_before = gamestate.duplicate(true)
	if not cmd.execute(gamestate):
		print(BaseCommand.CommandType.keys()[cmd.command_type]," 客户端指令执行失败 ",SessionData.player_id)
		##进行全量状态补救
		MultiplayerManager.request_full_sync()
		return
	gamestate._sequence_id = host_seq_id + 1
	command_history.append(cmd_dict)
	action_logged.emit(cmd.get_log_message(gamestate))
	#执行后切换状态
	PhaseSystem.check_and_advance_phase(gamestate)
	command_execute.emit(cmd,state_before,gamestate,"gamecontroller")
	#Events.game_state_updated.emit.call_deferred(gamestate,"gamecontroller")
	

func _on_apply_full_sync_as_client(sync_dict:Dictionary):
	command_history = bytes_to_var(sync_dict["command_history"]) 
	initial_state_dict = bytes_to_var(sync_dict["initial_state"]) 
	gamestate.deserialize_full_state(sync_dict["latest_state"])
	#执行后切换状态
	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit(gamestate,"full_sync")
	full_sync_update.emit(gamestate,command_history)
func _on_apply_save_data_as_client(save_bytes:PackedByteArray):
	var save_data = bytes_to_var(save_bytes)
	gamestate.from_dict(save_data["latest_state"])
	initial_state_dict = save_data["initial_state"]
	command_history = save_data["command_history"]
	#gamestate.from_dict(initial_state_dict.duplicate(true))
	for id in agents:
		agents[id].queue_free()
	agents.clear()
	SessionData.player_id = -1
	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit(gamestate,"full_sync")
	full_sync_update.emit(gamestate,command_history)
func _on_host_disconnect():
	#退出至大厅
	SessionData.game_reset()
	Events.scene_change_request.emit(SceneManager.SceneType.LOBBY)
func _on_received_seat(seat:int):
	##更改agent的id,根据模式调整
	if seat != -1:
		if not agents.has(seat):
			var agent = LocalPlayerAgent.new()
			agent.player_id = seat
			add_agent(agent)

	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit(gamestate,"full_sync")
