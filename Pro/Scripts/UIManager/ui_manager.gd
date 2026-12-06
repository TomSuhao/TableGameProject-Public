class_name UIManager
extends CanvasLayer
#========信号=============
signal user_action_received(type:ActionType,ctx:UserActionContext)
signal ai_start
#========枚举===============
enum ActionType{
	ROTATE,
	CONFIRM_MAP,
	CLICK_TILE,
	BUILD,
	ADVANCE,
	TECH_TILE,
	ACTION,
	CHOOSE_FEDERATION,
	ARTIFACT,
	SPACESHIP,
	FEDERATION,
	UNDO,
	CONFIRM,
	PASS,
	CHOOSE_BOOSTER,
	PLACE_BUILDING,
	CHOOSE_FACTION,
	EXCHANGE,
	SPECIAL_ACTION,
}
enum WindowType{
	RESEARCH,
	ROUND,
	ACTION,
	SCORE,
	FACTION,
	EXCHANGE,
	RECORD
}
#======引用节点===============
@export var map_ui: MapUI 
@export var player_ui: PlayerUI
@export var bottom_ui: BottomUI
@export var top_ui: TopUI
@export var research_board_ui: ResearchBoardUI
@export var action_ui: ActionUI
@export var round_ui: RoundUI
@export var score_ui: ScoreUI
@export var faction_board_ui: FactionBoardUI
@export var exchange_ui: ExchangeUI
@export var request_window: RequestPopup
@export var save_ui: SaveUI
@export var record_ui: RecordUI
@export var mini_window: MiniWindow
@export var federation_power_window: FederationPowerWindow
@export var mini_record: RichTextLabel
@export var mini_round: MiniRound 
@export var mini_booster: MiniBooster
@export var resource_change_window: ResourceChangeWindow
@export var setting_ui: SettingUI


@export var other_player_2: PlayerUI
@export var other_player_3: PlayerUI
@export var other_player_4: PlayerUI


#==========核心属性==============
var m_window_array:Array[Control]
var gamestate:GameState
#-------辅助属性-------------
var current_request_id = -1
var handle_request_id:Dictionary[int,bool]
var is_animation:bool = false
var command_queue:Array[Dictionary]
#=====虚函数===============
func _ready() -> void:
	m_window_array =[research_board_ui,action_ui,round_ui,score_ui,faction_board_ui,exchange_ui,record_ui]
	request_window.request_solve.connect(_on_request_solved)
	#if SessionData.game_ui_type == SessionData.UIType.MOBILE:
		#get_tree().root.content_scale_factor = 1.45
	#elif SessionData.game_ui_type == SessionData.UIType.PAD:
		#get_tree().root.content_scale_factor = 1.15
	get_tree().root.content_scale_factor = 1
	player_ui.is_local_player = true
#==========核心函数==========
func _on_local_command_received(command:BaseCommand):
	play_animation(command)
func _on_command_received(command:BaseCommand,state_before:GameState,state_after:GameState,source:String):
	if command.player_id == SessionData.player_id:
		var msg = command.get_log_message(state_after)
		if msg != "":
			mini_record.append_text(msg+"\n")
			mini_record.scroll_to_line(mini_record.get_line_count()-1)
		Events.game_state_updated.emit(state_after,source)
		#_on_game_state_updated(state_after,source)
		return
	_on_game_state_updated(state_before,source)
	
	var task = {
		"command":command,
		"state_before":state_before,
		"state_after":state_after,
		"source":"ui_manager",
	}
	command_queue.append(task)
	
	_process_queue()
func _process_queue():
	
	if is_animation or command_queue.is_empty():
		return
	is_animation = true
	var task = command_queue.pop_front()
	var cmd_array = CommandFactory.create_command_array(task.command)
	for cmd in cmd_array:
		if not is_animation:
			return
		cmd.execute(task.state_before)
		PhaseSystem.check_and_advance_phase(task.state_before)
		_on_game_state_updated(task.state_before,task.source)
		#播放动画
		play_animation(cmd)
		var msg = cmd.get_log_message(task.state_before)
		if msg != "":
			mini_record.append_text(msg+"\n")
			mini_record.scroll_to_line(mini_record.get_line_count()-1)
		##是否等待
		if cmd.is_animation_command() and is_inside_tree():
			top_ui.set_player_action_label(cmd.get_brief_message(task.state_before))
			await get_tree().create_timer(1).timeout
			top_ui.set_player_action_label("")
	if is_animation:
		is_animation = false
		Events.game_state_updated.emit(task.state_after,"gamecontroller")
		_process_queue()
	else :
		command_queue.clear()
func play_animation(cmd:BaseCommand):
	var event = cmd.to_visual_event()
	if not event.get("type") == null:
		match event.get("type"):
			"BUILD":
				map_ui.play_build_flash_anim(event.get("coords"))
func _on_game_state_updated(game:GameState,source:String):
	if source == "full_sync":
		is_animation = false
		command_queue.clear()
	##播放动画时，不更新其他来源状态
	if is_animation and source != "ui_manager":
		return
	
	gamestate = game
	_on_federation()
	
	set_up_local_id(game,source)
	action_ui._on_game_state_updated(game,source)
	bottom_ui._on_game_state_updated(game,source)
	exchange_ui._on_game_state_updated(game,source)
	faction_board_ui._on_game_state_updated(game,source)
	map_ui._on_game_state_updated(game,source)
	research_board_ui._on_game_state_updated(game,source)
	round_ui._on_game_state_updated(game,source)
	score_ui._on_game_state_updated(game,source)
	top_ui._on_game_state_updated(game,source)
	mini_window._on_game_state_updated(game,source)
	mini_booster._on_game_state_updated(game,source)
	mini_round._on_game_state_updated(game,source)
	lock_local_ui(game,source)
	on_update_request_window(game,source)
func set_up_local_id(game:GameState,source:String):
	##初始化
	other_player_2.hide()
	other_player_3.hide()
	other_player_4.hide()
	other_player_2.m_id = -1
	other_player_3.m_id = -1
	other_player_4.m_id = -1
	
	
	player_ui.m_id = SessionData.player_id
	var array:Array[int]
	for id in game._players:
		array.append(id)
	array.erase(SessionData.player_id)
	if SessionData.player_id == -1:
		player_ui.m_id = array.pop_front()
	player_ui._on_game_state_updated(game,source)
	for n in array.size():
		match n:
			0:
				other_player_2.m_id = array[0]
				other_player_2.show()
				other_player_2._on_game_state_updated(game,source)
			1:
				other_player_3.m_id = array[1]
				other_player_3.show()
				other_player_3._on_game_state_updated(game,source)
			2:
				other_player_4.m_id = array[2]
				other_player_4.show()
				other_player_4._on_game_state_updated(game,source)
	
func _on_request_solved(type:BaseRequestWindow.RequestPanelType,decision:Dictionary):
	handle_request_id[current_request_id] = true
	current_request_id = -1
	pass
func on_update_request_window(game:GameState,source:String):
	if is_animation:
		return
	if source == "full_sync":
		current_request_id = -1
		handle_request_id.clear()
		request_window.hide()
	if source == "localplayerstate":
		current_request_id = -1
		handle_request_id.clear()
		request_window.hide()
	if SessionData.player_id == -1:
		current_request_id = -1
		handle_request_id.clear()
		request_window.hide()
		return
	if not game.get_player_pending_requests(SessionData.player_id).is_empty():
		var pending_request = game.peek_request(SessionData.player_id)
		##加锁，防止多个玩家同时动的时候UI出现重复弹窗
		if handle_request_id.has( pending_request["request_id"]):
			print("阻止已完成弹窗任务")
			return
		if pending_request["request_id"] != current_request_id:
			current_request_id = pending_request["request_id"]
			match pending_request["request_type"]:
				PendingRequestFactory.PendingRequestType.PASSIVE_CHARGE:
					request_window.show_request({
						"type":BaseRequestWindow.RequestPanelType.PASSIVE_CHARGE,
						"power":pending_request["value"],
						"player":game.get_player(SessionData.player_id),
					})
				PendingRequestFactory.PendingRequestType.POWER_INCOME:
					request_window.show_request({
						"type":BaseRequestWindow.RequestPanelType.POWER_INCOME,
						"power":pending_request["value"]
					})
				PendingRequestFactory.PendingRequestType.FACTION_ABILITY:
					match pending_request["ability_id"]:
						45:#利爪sh吸魔
							request_window.show_request({
								"type":BaseRequestWindow.RequestPanelType.SPECIAL_PASSIVE_CHARGE,
								"num":pending_request["param"]["num"],
								"player":game.get_player(SessionData.player_id),
							})
						47:#伊塔爆豆拿板
							request_window.show_request({
								"type":BaseRequestWindow.RequestPanelType.GAIA_TECH_TILE,
								"num":pending_request["param"]["num"]
							})
						48:#人类盖亚获得资源
							request_window.show_request({
								"type":BaseRequestWindow.RequestPanelType.GAIA_RESOURCE,
								"power":pending_request["param"]["num"]
							})
						49:#智械选择行动
							request_window.show_request({
								"type":BaseRequestWindow.RequestPanelType.CHOOSE_ACTION,
								"action":pending_request["param"]["action"]
							})
						20:#利爪脑石使用选择
							request_window.show_request({
								"type":BaseRequestWindow.RequestPanelType.SPECIAL_POWER_SPEND
							})
				_:
					bottom_ui.set_action_button_disabled(false)
				
		
	else:
		current_request_id = -1

func _on_update_prompt(prompt:String,type:TopUI.BannerType):
	if is_animation:
		return
	top_ui._on_update_prompt(prompt,type)
func _on_update_action_button(action_dict:Dictionary[String,bool]):
	if is_animation:
		return
	bottom_ui._on_update_action_button(action_dict)
func lock_local_ui(game:GameState,source:String):
	if source == "localplayerstate":
		bottom_ui.set_action_button_disabled(false)
	else:
		resource_change_window.hide()
	if is_animation :
		bottom_ui.set_action_button_disabled(true)
		return
	var should_my_turn = game.get_current_player_id() == SessionData.player_id
	var is_command_submitted = game._round_state.is_phase_triggered
		
	if should_my_turn and not is_command_submitted:
		bottom_ui.set_action_button_disabled(false)
	else:
		bottom_ui.set_action_button_disabled(true)
func _on_action_logged(msg:String):
	record_ui._on_action_logged(msg)
func _on_full_syne_update(game:GameState,cmds:Array[Dictionary]):
	mini_record.clear()
	for cmd_dict in cmds:
		var cmd = CommandFactory.create_from_dict(cmd_dict)
		var msg = cmd.get_log_message(game)
		if msg != "":
			mini_record.append_text(msg+"\n")
	mini_record.scroll_to_line(mini_record.get_line_count()-1)
	record_ui._on_full_syne_update(game,cmds)
func _on_map_ui_map_clicked(coords:Vector2i) -> void:
	var ctx = UserActionContext.new()
	ctx.coords = coords
	user_action_received.emit(ActionType.CLICK_TILE,ctx)
##==================信号事件==================
func _on_bottom_ui_build(type: Enums.BuildingType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.BUILD,ctx)

func _on_research_board_ui_advance(type: Enums.ResearchType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.ADVANCE,ctx)

func _on_research_board_ui_select_tech_tile(type: Enums.TechTileType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.TECH_TILE,ctx)
func _on_bottom_ui_enter_spaceship() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.SPACESHIP,ctx)
	
func _on_action_ui_take_action(type: Enums.ActionType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.ACTION,ctx)
func _on_action_ui_take_artifact(type: Enums.ArtifactType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.ARTIFACT,ctx)
func _on_bottom_ui_federation_selected() -> void:
	map_ui.toggle_multi_select()
	if map_ui.m_multi_select:
		federation_power_window.show()
		federation_power_window.initalize(gamestate,gamestate.get_player(SessionData.player_id))
	else:
		federation_power_window.hide()
	bottom_ui.set_federation_active(map_ui.m_multi_select)
func _on_bottom_ui_federate() -> void:
	var ctx = UserActionContext.new()
	ctx.array = map_ui.m_multi_select_coords.duplicate()
	user_action_received.emit(ActionType.FEDERATION,ctx)
func _on_action_ui_tech_tile_select(type: Enums.TechTileType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.TECH_TILE,ctx)
func _on_action_ui_choose_federation(type: Enums.FederationType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.CHOOSE_FEDERATION,ctx)
func _on_bottom_ui_undo() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.UNDO,ctx)
func _on_bottom_ui_confirm() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.CONFIRM,ctx)
func _on_bottom_ui_pass_turn() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.PASS,ctx)
func _on_round_ui_booster_select(type: Enums.BoosterType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.CHOOSE_BOOSTER,ctx)
func _on_faction_board_ui_choose_faction(type: Enums.FactionType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.CHOOSE_FACTION,ctx)
func _on_bottom_ui_place_building() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.PLACE_BUILDING,ctx)
func _on_bottom_ui_special_action() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.SPECIAL_ACTION,ctx)
func _on_exchange_ui_exchange(id: int, times: int) -> void:
	var ctx = UserActionContext.new()
	ctx.type = id
	ctx.value = times
	user_action_received.emit(ActionType.EXCHANGE,ctx)
func _on_bottom_ui_confirm_map() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.CONFIRM_MAP,ctx)

func _on_bottom_ui_rotate_60() -> void:
	var ctx = UserActionContext.new()
	user_action_received.emit(ActionType.ROTATE,ctx)

func _on_top_ui_return_lobby() -> void:
	if MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER:
		MultiplayerManager.leave_server_room()
	else:
		MultiplayerManager.disconnect_from_network()
	Events.scene_change_request.emit(SceneManager.SceneType.LOBBY)
	
func _on_player_ui_select_federation(type: Enums.FederationType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.CHOOSE_FEDERATION,ctx)

func _on_player_ui_select_tech_tile(type: Enums.TechTileType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.TECH_TILE,ctx)
func _on_player_ui_action_activate(type: Enums.ActionType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.ACTION,ctx)
func _on_mini_booster_booster_selected(type: Enums.BoosterType) -> void:
	var ctx = UserActionContext.new()
	ctx.type = type
	user_action_received.emit(ActionType.CHOOSE_BOOSTER,ctx)
func _on_top_ui_load() -> void:
	save_ui.visible = !save_ui.visible
	if save_ui.visible:
		save_ui._refresh_save_list()
func _on_top_ui_setting() -> void:
	setting_ui.visible = !setting_ui.visible
func _on_bottom_ui_window_bottom(type: WindowType) -> void:
	if current_window_show() == type:
		close_all_window()
	else:
		show_window(type)
	
func close_all_window():
	for window in m_window_array:
		window.set_visible(false)
	
func show_window(type:WindowType):
	close_all_window()
	for window in m_window_array:
		if window.window_type == type:
			window.set_visible(true)

func current_window_show()->WindowType:
	for window in m_window_array:
		if window.is_visible():
			return window.window_type
	return -1

func _on_federation():
	federation_power_window.hide()
	map_ui.close_multi_select()
	bottom_ui.set_federation_active(map_ui.m_multi_select)
class UserActionContext:
	var coords:Vector2i
	var array:Array
	var type:int##可以表示id或者类型
	var accept:bool
	var value:int



	


func _on_button_button_down() -> void:
	ai_start.emit()
	


func _on_button_2_button_down() -> void:
	if SessionData.player_id != -1:
		var ai_agent = MCTSAgent.new(SessionData.player_id,AIGenome.new())
		ai_agent.player_id = SessionData.player_id
		#var cmd_dict = ai_agent._get_legal_actions(gamestate)
		#var cmds = cmd_dict["cmds"]
		var cmds = ai_agent.think_and_get_action(gamestate)
		for cmd in cmds:
			print(cmd.get_log_message(gamestate))
			print(cmd.to_dict())
		ai_agent.queue_free()
