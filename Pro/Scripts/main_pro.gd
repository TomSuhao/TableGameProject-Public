##Main：初始化Manager，将GameState注入到其他模块
##UIManager（UIM）：只负责UI显示，不做游戏业务计算。作为玩家输入的口。UM仅根据PlayerManager提供的可行性去调整UI显示，监听GameController信号
##PlayerAgent（PA）：负责UM传输过来的输入调用Validator进行深度验证，阻止不可行的操作。将玩家的操作整理成Command的信息发送GameController
##GameController（GC）：负责游戏流程协调，并将Command按照流程发送给GameState和NetworkManager，监听GameState的信号，在游戏状态更新后协调各个模块
##GameState（GS）：负责存储游戏状态，仅保留游戏状态更改的业务计算。处理Command信息，调用Validator进行深度验证。更新游戏状态后，发送信号给GC协调
##NetworkManager（NM）：负责网络连接，发送和接受消息。序列化和反序列化GameState和Command。远程接受到Command后，发送给GC协调
##Validator（Val）：游戏验证器，负责处理游戏规则，操作可行性判断。将Config的信息整理进规则验证玩家操作
##System（Sys）：游戏系统纯函数工具类，在一个脚本整合了一个游戏模块验证器，计算器和执行器的内容
##Command（Cmd）：游戏指令信息，保存玩家游戏指令，序列化后以广播给其他客户端。Validator处理Command给出合理性判断
##Config（Cfg）：游戏配置，通过配置类保存游戏配置，Validator从中调取游戏配置结合规则做验证，同时提高了游戏拓展性
##UndoManager(UDM):撤销模块，负责保存本回合GS游戏快照，以及Cmd栈。通过回复到快照状态执行撤销行动
##ReplayManager（RM）:回放模块，保存Cmd序列，直接发送Cmd到GS，通过RM模块调用回放UIM
##InteractionManager（IM）互动模块，负责处理其他玩家回合对本玩家的互动事件交互。GC调用此模块保存其他玩家的选项，发送状态给UIM，事件完成后再统一展示，销毁互动模块
##游戏信息流：玩家操作-UM反馈并发送信号-PA生成Command，调用val，GC协调流程，Cmd调用excute更新GS游戏状态
##同时：GC发送Cmd-NM序列化后广播
##远程：NM接受到Cmd反序列化-GC接受到Cmd协调发送给GS-GS更新游戏状态（相信权威客户端）
extends Node

var ui_manager: UIManager
@onready var game_controller: GameController = $GameController
@onready var mobile_ui_manager: UIManager = $UIManager2
@onready var pc_ui_manager: UIManager = $UIManager
@onready var pad_ui_manager: UIManager = $UIManager3
@onready var map_ui: MapUI = $MapUI
@onready var mobile_portrait_ui_manager: UIManager = $UIManager4


func _ready() -> void:
	mobile_ui_manager.hide()
	pc_ui_manager.hide()
	pad_ui_manager.hide()
	if SessionData.game_ui_type == SessionData.UIType.MOBILE:
		if _is_portrait():
			ui_manager = mobile_portrait_ui_manager
			mobile_portrait_ui_manager.show()
		else:
			ui_manager = mobile_ui_manager
			mobile_ui_manager.show()
	elif SessionData.game_ui_type == SessionData.UIType.PC:
		ui_manager = pc_ui_manager
		pc_ui_manager.show()
	elif SessionData.game_ui_type == SessionData.UIType.PAD:
		ui_manager = pad_ui_manager
		pad_ui_manager.show()
	#UI信号连接
	game_controller.command_execute.connect(ui_manager._on_command_received)
	game_controller.action_logged.connect(ui_manager._on_action_logged)
	game_controller.full_sync_update.connect(ui_manager._on_full_syne_update)
	ui_manager.ai_start.connect(game_controller._on_ai_start)
	ui_manager.top_ui.undo_player.connect(game_controller.on_undo_player)
	Events.game_state_updated.connect(ui_manager._on_game_state_updated)
	map_ui.federation_select.connect(ui_manager.federation_power_window.on_tile_select)
	##设置本地代理
	if SessionData.current_mode == SessionData.GameMode.TEST:
		_setup_ai_agent()
	else:
		_setup_local_agent()
	if multiplayer.is_server():
		_setup_as_host()
	else:
		_setup_as_client()

func _setup_local_agent():
	if SessionData.player_id == -1:
		return
	var local_id = SessionData.player_id
	var agent = LocalPlayerAgent.new()
	agent.player_id = local_id
	game_controller.add_agent(agent)
func _setup_ai_agent():
	for i in 4:
		var agent = MCTSAgent.new(i,AIGenome.new())
		game_controller.add_agent(agent)
func _setup_as_host():
	var gamestate:GameState
	if SessionData.current_mode == SessionData.GameMode.ONLINE:
		gamestate = SetupSystem.apply_setup_game_online(MultiplayerManager.peer_to_player)
	if SessionData.current_mode == SessionData.GameMode.LOCAL:
		gamestate  = SetupSystem.apply_setup_game_local(SessionData.players_info.size())
	if SessionData.current_mode == SessionData.GameMode.TEST:
		gamestate  = SetupSystem.apply_setup_game_local(SessionData.players_info.size())
	game_controller.gamestate = gamestate
	game_controller.initial_state_dict = gamestate.duplicate(true).to_dict()
	PhaseSystem.check_and_advance_phase(gamestate)
	Events.game_state_updated.emit(gamestate,"full_sync")
	game_controller.send_sync_to_clients()
func _setup_as_client():
	var gamestate = GameState.new()
	game_controller.gamestate = gamestate

func _hide_all_ui_managers() -> void:
	pc_ui_manager.hide()
	mobile_ui_manager.hide()
	pad_ui_manager.hide()
	mobile_portrait_ui_manager.hide()

func _select_ui_manager() -> UIManager:
	match SessionData.game_ui_type:
		SessionData.UIType.PC:
			return pc_ui_manager
		SessionData.UIType.PAD:
			return pad_ui_manager
		SessionData.UIType.MOBILE:
			if _is_portrait():
				return mobile_portrait_ui_manager
			return mobile_ui_manager
	return pc_ui_manager

func _is_portrait() -> bool:
	var viewport_size = get_tree().root.size
	return viewport_size.y > viewport_size.x

func _on_game_controller_local_agent_created(agent: LocalPlayerAgent) -> void:
	agent.local_command_execute.connect(ui_manager._on_local_command_received)
	agent.player_confirm.connect(ui_manager.close_all_window)
	agent.player_confirm.connect(func():ui_manager.resource_change_window.hide())
	agent.update_action_available.connect(ui_manager._on_update_action_button)
	agent.update_ui_prompt.connect(ui_manager._on_update_prompt)
	agent.update_resource_change.connect(ui_manager.resource_change_window.on_resource_change)
	ui_manager.user_action_received.connect(agent._on_user_input)
	ui_manager.request_window.request_solve.connect(agent._on_request_solve)
