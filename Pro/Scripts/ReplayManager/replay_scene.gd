#回放系统
extends Node

var ui_manager: UIManager
@onready var replay_manager: ReplayManager = $ReplayManager
@onready var mobile_ui_manager: UIManager = $UIManager2
@onready var pc_ui_manager: UIManager = $UIManager
@onready var pad_ui_manager: UIManager = $UIManager3
@onready var replay_bottom_ui: ReplayBottomUI = $UIManager/Replay_bottom_UI


func _ready() -> void:
	mobile_ui_manager.hide()
	pc_ui_manager.hide()
	pad_ui_manager.hide()
	#if SessionData.game_ui_type == SessionData.UIType.MOBILE:
		#ui_manager = mobile_ui_manager
		#mobile_ui_manager.show()
	#elif SessionData.game_ui_type == SessionData.UIType.PC:
		#ui_manager = pc_ui_manager
		#pc_ui_manager.show()
	#elif SessionData.game_ui_type == SessionData.UIType.PAD:
		#ui_manager = pad_ui_manager
		#pad_ui_manager.show()
	ui_manager = pc_ui_manager
	pc_ui_manager.show()
	ui_manager.bottom_ui.hide_all()
	replay_manager.command_execute.connect(ui_manager._on_command_received)
	replay_manager.action_logged.connect(ui_manager._on_action_logged)
	replay_manager.full_sync_update.connect(ui_manager._on_full_syne_update)
	replay_bottom_ui.step_forward.connect(replay_manager._on_step_forward)
	replay_bottom_ui.step_backward.connect(replay_manager._on_step_backward)
	replay_bottom_ui.jump_to.connect(replay_manager._on_jump_to)
	Events.game_state_updated.connect(ui_manager._on_game_state_updated)
