class_name ChatPanel
extends CanvasLayer

## 大厅和局内共用的聊天浮窗。
## 该脚本只读取 ChatManager 的客户端显示镜像，不接触游戏状态或回合输入。

## 香港标准时间相对 UTC 的固定秒数偏移。
const HONG_KONG_UTC_OFFSET_SECONDS: int = 8 * 60 * 60
## 大厅 PC 布局；大厅使用右下角定位，right 墠大向左，bottom 增大向上。
const LOBBY_PC_LAYOUT: Dictionary = {
	"expanded_right": 20.0, "expanded_bottom": 70.0,
	"expanded_width": 500.0, "expanded_height": 500.0,
	"collapsed_right": 20.0, "collapsed_bottom": 70.0,
	"collapsed_width": 500.0, "collapsed_height": 48.0,
	"hidden_right": 20.0, "hidden_bottom": 70.0,
	"hidden_width": 96.0, "hidden_height": 48.0,
}
## 大厅 Pad 布局，与 PC 参数完全独立。
const LOBBY_PAD_LAYOUT: Dictionary = {
	"expanded_right": 16.0, "expanded_bottom": 70.0,
	"expanded_width": 500.0, "expanded_height": 500.0,
	"collapsed_right": 16.0, "collapsed_bottom": 70.0,
	"collapsed_width": 500, "collapsed_height": 48.0,
	"hidden_right": 16.0, "hidden_bottom": 70.0,
	"hidden_width": 96.0, "hidden_height": 48.0,
}
## 大厅手机横屏布局，以 1613x745 的设计分辨率为基准。
const LOBBY_LANDSCAPE_LAYOUT: Dictionary = {
	"expanded_right": 16.0, "expanded_bottom": 70.0,
	"expanded_width": 400.0, "expanded_height": 410.0,
	"collapsed_right": 16.0, "collapsed_bottom": 70.0,
	"collapsed_width": 400.0, "collapsed_height": 48.0,
	"hidden_right": 16.0, "hidden_bottom": 70.0,
	"hidden_width": 96.0, "hidden_height": 48.0,
}
## 大厅手机竖屏布局，以 939x1664 的设计分辨率为基准。
const LOBBY_PORTRAIT_LAYOUT: Dictionary = {
	"expanded_right": 16.0, "expanded_bottom": 70.0,
	"expanded_width": 500.0, "expanded_height": 500.0,
	"collapsed_right": 16.0, "collapsed_bottom": 70.0,
	"collapsed_width": 500.0, "collapsed_height": 48.0,
	"hidden_right": 16.0, "hidden_bottom": 70.0,
	"hidden_width": 96.0, "hidden_height": 48.0,
}

## 局内 PC 布局；局内使用左下角定位，left 增大向右，bottom 增大向上。
const GAME_PC_LAYOUT: Dictionary = {
	"expanded_left": 960.0, "expanded_bottom": 60.0,
	"expanded_width": 500.0, "expanded_height": 500.0,
	"collapsed_left": 960.0, "collapsed_bottom": 60.0,
	"collapsed_width": 500.0, "collapsed_height": 48.0,
	"hidden_left": 1360.0, "hidden_bottom": 60.0,
	"hidden_width": 100.0, "hidden_height": 48.0,
	"hide_left": 1400.0, "hide_bottom": 60.0,
	"hide_width": 60.0, "hide_height": 48.0,
}
## 局内 Pad 布局，与 PC 参数完全独立。
const GAME_PAD_LAYOUT: Dictionary = {
	"expanded_left": 750.0, "expanded_bottom": 100.0,
	"expanded_width": 500, "expanded_height": 500.0,
	"collapsed_left": 750.0, "collapsed_bottom": 100.0,
	"collapsed_width": 500.0, "collapsed_height": 48.0,
	"hidden_left": 1150.0, "hidden_bottom": 100.0,
	"hidden_width": 100.0, "hidden_height": 48.0,
	"hide_left": 1190.0, "hide_bottom": 100.0,
	"hide_width": 60.0, "hide_height": 48.0,
}
## 局内手机横屏布局，以 1613x745 的设计分辨率为基准。
const GAME_LANDSCAPE_LAYOUT: Dictionary = {
	"expanded_left": 466.0, "expanded_bottom": 65.0,
	"expanded_width": 400.0, "expanded_height": 410.0,
	"collapsed_left": 466.0, "collapsed_bottom": 65.0,
	"collapsed_width": 400.0, "collapsed_height": 48.0,
	"hidden_left": 466.0, "hidden_bottom": 65.0,
	"hidden_width": 100.0, "hidden_height": 48.0,
	"hide_left": 806.0, "hide_bottom": 65.0,
	"hide_width": 60.0, "hide_height": 48.0,
}
## 局内手机竖屏布局，以 939x1664 的设计分辨率为基准。
const GAME_PORTRAIT_LAYOUT: Dictionary = {
	"expanded_left": 485.0, "expanded_bottom": 445.0,
	"expanded_width": 450.0, "expanded_height": 500.0,
	"collapsed_left": 485.0, "collapsed_bottom": 445.0,
	"collapsed_width": 450.0, "collapsed_height": 48.0,
	"hidden_left": 835.0, "hidden_bottom": 445.0,
	"hidden_width": 100.0, "hidden_height": 48.0,
	"hide_left": 875.0, "hide_bottom": 445.0,
	"hide_width": 60.0, "hide_height": 48.0,
}

## 当前场景允许显示的频道；大厅实例为0，主游戏实例为1。
@export_enum("大厅:0", "局内:1") var expected_channel: int = 0

## 覆盖整个 viewport 的输入容器，仅可见聊天控件接收鼠标或触摸事件。
@onready var interface_root: Control = $InterfaceRoot
## 展开状态的聊天面板。
@onready var expanded_panel: PanelContainer = $InterfaceRoot/ExpandedPanel
## 折叠状态的单行最新消息按钮。
@onready var collapsed_button: Button = $InterfaceRoot/CollapsedButton
## 折叠条右侧用于隐藏局内聊天的按钮。
@onready var hide_collapsed_button: Button = $InterfaceRoot/HideCollapsedButton
## 隐藏状态下用于恢复局内聊天显示的小按钮。
@onready var reopen_button: Button = $InterfaceRoot/ReopenButton
## 显示当前频道名称的标题标签。
@onready var title_label: Label = $InterfaceRoot/ExpandedPanel/Margin/VBox/Header/Title
## 显示历史和实时消息的只读富文本控件，BBCode 保持禁用。
@onready var message_log: RichTextLabel = $InterfaceRoot/ExpandedPanel/Margin/VBox/MessageLog
## 用户查看旧消息时出现的“有新消息”跳转按钮。
@onready var new_message_button: Button = $InterfaceRoot/ExpandedPanel/Margin/VBox/NewMessageButton
## 显示发送失败原因的临时反馈标签。
@onready var feedback_label: Label = $InterfaceRoot/ExpandedPanel/Margin/VBox/Feedback
## 用户输入单行聊天内容的编辑框。
@onready var message_input: LineEdit = $InterfaceRoot/ExpandedPanel/Margin/VBox/InputRow/MessageInput
## 提交当前输入内容的发送按钮。
@onready var send_button: Button = $InterfaceRoot/ExpandedPanel/Margin/VBox/InputRow/SendButton

## 当前浮窗是否处于展开状态。
var _is_expanded: bool = false
## 当前局内聊天是否处于用户主动隐藏状态；仅影响客户端 UI，不影响消息接收和缓存。
var _is_hidden: bool = false
## 折叠期间累计收到的实时未读消息数量。
var _unread_count: int = 0
## 当前频道最新消息的格式化单行文本。
var _latest_message_text: String = ""
## 反馈消息版本号，防止较早的隐藏计时器覆盖较新的错误提示。
var _feedback_revision: int = 0
## 上一次应用到布局的虚拟键盘逻辑像素偏移，用于仅在变化时重算布局。
var _last_virtual_keyboard_offset: float = -1.0
## 网页端输入框聚焦前的 visualViewport CSS 高度，用于绕过 iPad Safari 的页面自动滚动干扰。
var _web_visual_viewport_baseline_height: float = -1.0
## 网页端建立键盘基准时的 Canvas CSS 高度，用于把 CSS 像素换算成 Godot 逻辑像素。
var _web_canvas_baseline_height: float = -1.0
## 网页端建立键盘基准时的 Godot viewport 逻辑高度。
var _web_godot_viewport_baseline_height: float = -1.0
## 滚动到最新消息任务版本号，防止连续追加消息产生的旧延迟任务覆盖新状态。
var _scroll_to_latest_revision: int = 0
## 历史在面板隐藏时同步完成后，记录展开时仍需滚动到最新消息。
var _scroll_to_latest_when_visible: bool = false


## 连接聊天信号、按钮事件和 viewport 尺寸变化，并恢复当前显示镜像。
func _ready() -> void:
	ChatManager.availability_changed.connect(_on_availability_changed)
	ChatManager.history_sync_started.connect(_on_history_sync_started)
	ChatManager.history_chunk_received.connect(_on_history_chunk_received)
	ChatManager.history_sync_finished.connect(_on_history_sync_finished)
	ChatManager.message_received.connect(_on_message_received)
	ChatManager.send_rejected.connect(_on_send_rejected)
	ChatManager.chat_reset.connect(_on_chat_reset)
	var viewport := get_viewport()
	if viewport != null:
		viewport.size_changed.connect(_update_layout)
	collapsed_button.pressed.connect(_expand_chat)
	new_message_button.pressed.connect(_scroll_to_latest)
	message_input.text_submitted.connect(_on_message_submitted)
	message_input.focus_entered.connect(_on_message_input_focus_entered)
	send_button.pressed.connect(_submit_current_message)
	hide_collapsed_button.pressed.connect(_hide_chat)
	reopen_button.pressed.connect(_show_hidden_chat)
	$InterfaceRoot/ExpandedPanel/Margin/VBox/Header/CloseButton.pressed.connect(_collapse_chat)
	_refresh_from_manager()
	_update_layout()


## 场景快速切换或重连时主动断开 viewport 信号，避免退出树期间再次执行布局。
func _exit_tree() -> void:
	var viewport := get_viewport()
	if viewport != null and viewport.size_changed.is_connected(_update_layout):
		viewport.size_changed.disconnect(_update_layout)


## 局内实例在离开专用服务器模式后隐藏；大厅实例始终保留，并监测移动端虚拟键盘高度。
func _process(_delta: float) -> void:
	if expected_channel == ChatManager.Channel.GAME and interface_root.visible and not ChatManager.is_available():
		interface_root.visible = false
		return
	if DisplayServer.get_name() == "headless" or not _uses_virtual_keyboard_avoidance() or not _is_expanded:
		return
	var viewport := get_viewport()
	if viewport == null:
		return
	var viewport_size := viewport.get_visible_rect().size
	var keyboard_offset := _get_virtual_keyboard_height(viewport_size)
	if absf(keyboard_offset - _last_virtual_keyboard_offset) > 0.5:
		_last_virtual_keyboard_offset = keyboard_offset
		_update_layout()


## 使用 ChatManager 当前状态重建场景切换后的聊天界面。
func _refresh_from_manager() -> void:
	_clear_visual_history()
	if ChatManager.is_available() and ChatManager.get_active_channel() == expected_channel:
		var channel := ChatManager.get_active_channel()
		for message in ChatManager.get_messages(channel):
			_append_message(message, false)
		_on_availability_changed(true, channel)
		_scroll_to_latest()
	else:
		_on_availability_changed(false, expected_channel)


## 根据服务端聊天可用状态显示或隐藏整个浮窗，并更新频道标题。
func _on_availability_changed(is_available: bool, channel: int) -> void:
	## 大厅入口不依赖房间或当前连接状态；局内入口只在服务器确认局内频道后显示。
	interface_root.visible = expected_channel == ChatManager.Channel.LOBBY or (
		is_available
		and channel == expected_channel
		and MultiplayerManager.current_net_mode == MultiplayerManager.NetMode.SERVER
	)
	if not interface_root.visible:
		return
	title_label.text = "大厅聊天" if expected_channel == ChatManager.Channel.LOBBY else "房间聊天"
	## 隐藏状态只对局内聊天生效；大厅始终沿用展开/折叠两态。
	if expected_channel == ChatManager.Channel.GAME and _is_hidden:
		expanded_panel.visible = false
		collapsed_button.visible = false
		reopen_button.visible = true
	else:
		expanded_panel.visible = _is_expanded
		collapsed_button.visible = not _is_expanded
		reopen_button.visible = false
	hide_collapsed_button.visible = expected_channel == ChatManager.Channel.GAME and not _is_expanded and not _is_hidden
	_update_collapsed_text()
	_update_layout()


## 开始完整历史同步时清空现有文本和折叠态计数。
func _on_history_sync_started(channel: int) -> void:
	if channel != expected_channel or channel != ChatManager.get_active_channel():
		return
	_clear_visual_history()
	title_label.text = "大厅聊天" if channel == ChatManager.Channel.LOBBY else "房间聊天"


## 将一批历史增量追加到消息区；历史消息不会增加未读数量。
func _on_history_chunk_received(channel: int, messages: Array[Dictionary]) -> void:
	if channel != expected_channel or channel != ChatManager.get_active_channel():
		return
	for message in messages:
		_append_message(message, false)
	_update_collapsed_text()


## 完整历史同步结束后滚动到最新消息。
func _on_history_sync_finished(channel: int) -> void:
	if channel == expected_channel and channel == ChatManager.get_active_channel():
		_scroll_to_latest()


## 处理一条实时消息；折叠时累计未读，展开并查看旧消息时保留滚动位置。
func _on_message_received(message: Dictionary) -> void:
	if int(message.get("channel", -1)) != expected_channel or expected_channel != ChatManager.get_active_channel():
		return
	var was_at_bottom := _is_log_at_bottom()
	_append_message(message, _is_expanded and was_at_bottom)
	if not _is_expanded:
		_unread_count += 1
	elif not was_at_bottom:
		new_message_button.visible = true
	_update_collapsed_text()


## 展示服务端拒绝原因，并在三秒后隐藏当前版本的提示。
func _on_send_rejected(reason: String) -> void:
	_feedback_revision += 1
	var current_revision := _feedback_revision
	feedback_label.text = reason
	feedback_label.visible = true
	await get_tree().create_timer(3.0).timeout
	if current_revision == _feedback_revision:
		feedback_label.visible = false


## 网络离开或切换房间时隐藏 UI 并清除全部视觉状态。
func _on_chat_reset() -> void:
	_is_expanded = false
	_is_hidden = false
	## 清除上一次系统键盘高度，避免重新连接并再次展开后跳过首次布局更新。
	_reset_keyboard_avoidance_state()
	_clear_visual_history()
	hide_collapsed_button.visible = false
	reopen_button.visible = false
	interface_root.visible = false


## 展开聊天窗口并清空折叠未读计数；不主动聚焦输入框，避免窗口展开时立即弹出软键盘。
func _expand_chat() -> void:
	_is_hidden = false
	_is_expanded = true
	_reset_keyboard_avoidance_state()
	_unread_count = 0
	expanded_panel.visible = true
	collapsed_button.visible = false
	reopen_button.visible = false
	hide_collapsed_button.visible = false
	new_message_button.visible = false
	_update_collapsed_text()
	_update_layout()
	## 历史同步通常发生在折叠状态；必须等展开窗口完成排版后再滚动到底部。
	_scroll_to_latest()


## 收起聊天窗口并释放输入焦点，使游戏快捷键恢复正常接收。
func _collapse_chat() -> void:
	_is_hidden = false
	_is_expanded = false
	## 收起后丢弃旧键盘高度，防止下一次展开时把相同高度误判为“没有变化”。
	_reset_keyboard_avoidance_state()
	message_input.release_focus()
	expanded_panel.visible = false
	collapsed_button.visible = true
	reopen_button.visible = false
	hide_collapsed_button.visible = expected_channel == ChatManager.Channel.GAME
	_update_layout()


## 隐藏房间聊天窗口，但继续接收并缓存消息；恢复时从折叠条继续查看。
func _hide_chat() -> void:
	if expected_channel != ChatManager.Channel.GAME:
		return
	_is_hidden = true
	_is_expanded = false
	message_input.release_focus()
	_reset_keyboard_avoidance_state()
	expanded_panel.visible = false
	collapsed_button.visible = false
	hide_collapsed_button.visible = false
	reopen_button.visible = true
	_update_collapsed_text()
	_update_layout()


## 从隐藏状态恢复为折叠条；点击折叠条后才展开完整聊天窗口。
func _show_hidden_chat() -> void:
	if expected_channel != ChatManager.Channel.GAME:
		return
	_is_hidden = false
	_is_expanded = false
	expanded_panel.visible = false
	collapsed_button.visible = true
	reopen_button.visible = false
	hide_collapsed_button.visible = expected_channel == ChatManager.Channel.GAME
	_update_collapsed_text()
	_update_layout()


## 用户点击输入框、准备弹出软键盘时记录网页端可视区域基准。
## 该信号发生在 Safari 调整 visualViewport 之前；发送后程序恢复焦点时沿用已有基准。
func _on_message_input_focus_entered() -> void:
	if _web_visual_viewport_baseline_height < 0.0:
		_capture_web_visual_viewport_baseline()


## 处理 LineEdit 的提交信号；参数由 Godot 提供，实际发送统一读取当前输入框。
func _on_message_submitted(_submitted_text: String) -> void:
	_submit_current_message()
	## Enter 提交后立即恢复文本编辑；与 keep_editing_on_text_submit 一起覆盖桌面和移动端行为。
	_refocus_message_input()


## 将当前输入提交给 ChatManager，并清空非空输入框。
func _submit_current_message() -> void:
	if not ChatManager.is_available() or ChatManager.get_active_channel() != expected_channel:
		_on_send_rejected("聊天频道正在连接或切换，请稍后再试")
		_refocus_message_input()
		return
	var content := message_input.text
	if content.strip_edges().is_empty():
		ChatManager.send_message(content)
		_refocus_message_input()
		return
	ChatManager.send_message(content)
	message_input.clear()
	_refocus_message_input()


## 在当前按钮或键盘输入事件处理完成后重新聚焦发送框。
## 使用延迟调用可避免发送按钮在 pressed 回调结束后重新抢走键盘焦点。
func _refocus_message_input() -> void:
	if not _is_expanded or not message_input.is_inside_tree():
		return
	message_input.grab_focus.call_deferred()


## 清空消息文本、最新预览、未读数量及滚动提示。
func _clear_visual_history() -> void:
	message_log.clear()
	_latest_message_text = ""
	_unread_count = 0
	new_message_button.visible = false
	feedback_label.visible = false
	_update_collapsed_text()


## 格式化并追加一条消息；大厅显示固定 UTC+8 的月日和时分，局内不显示时间。
func _append_message(message: Dictionary, allow_auto_scroll: bool) -> void:
	var formatted_message := _format_message(message)
	if formatted_message.is_empty():
		return
	_latest_message_text = formatted_message
	message_log.append_text(formatted_message + "\n")
	if allow_auto_scroll:
		_scroll_to_latest()


## 将服务端消息结构转换为最终纯文本显示格式。
func _format_message(message: Dictionary) -> String:
	if not message.has("sender_name") or not message.has("content"):
		return ""
	var sender_name := str(message["sender_name"])
	var content := str(message["content"])
	if int(message.get("channel", ChatManager.Channel.LOBBY)) == ChatManager.Channel.GAME:
		return "%s : %s" % [sender_name, content]
	var hong_kong_unix := int(message.get("sent_at_unix", 0)) + HONG_KONG_UTC_OFFSET_SECONDS
	var date_time := Time.get_datetime_dict_from_unix_time(hong_kong_unix)
	return "[%02d-%02d %02d:%02d] %s : %s" % [
		int(date_time["month"]),
		int(date_time["day"]),
		int(date_time["hour"]),
		int(date_time["minute"]),
		sender_name,
		content,
	]


## 更新折叠按钮文本，始终展示最新一条消息并在末尾附加未读数量。
func _update_collapsed_text() -> void:
	var preview_text := _latest_message_text if not _latest_message_text.is_empty() else "聊天"
	if expected_channel == ChatManager.Channel.LOBBY and not ChatManager.is_available():
		preview_text = "大厅聊天（未连接）"
	elif ChatManager.is_available() and ChatManager.get_active_channel() != expected_channel:
		preview_text = "聊天频道切换中"
	if _unread_count > 0:
		preview_text += "  (%d)" % _unread_count
	collapsed_button.text = preview_text
	## 隐藏状态下只显示固定恢复入口，不泄露最新聊天内容或未读数量。
	reopen_button.text = "聊天"


## 判断消息区当前是否位于底部附近，用于保护用户查看旧消息时的滚动位置。
func _is_log_at_bottom() -> bool:
	var scroll_bar := message_log.get_v_scroll_bar()
	return scroll_bar.value >= scroll_bar.max_value - scroll_bar.page - 4.0


## 请求在消息区可见并完成排版后滚动到底部；隐藏状态只记录待处理标志。
func _scroll_to_latest() -> void:
	new_message_button.visible = false
	if not _is_expanded or not expanded_panel.visible:
		_scroll_to_latest_when_visible = true
		return
	_scroll_to_latest_when_visible = false
	_scroll_to_latest_revision += 1
	_scroll_to_latest_after_layout.call_deferred(_scroll_to_latest_revision)


## RichTextLabel 在刚显示或批量追加文本后需要等待布局更新，随后直接设置滚动条最大值最可靠。
func _scroll_to_latest_after_layout(revision: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if (
		revision != _scroll_to_latest_revision
		or not _is_expanded
		or not is_instance_valid(message_log)
		or not message_log.is_visible_in_tree()
	):
		return
	var scroll_bar := message_log.get_v_scroll_bar()
	scroll_bar.value = scroll_bar.max_value
	_scroll_to_latest_when_visible = false


## 选择大厅或局内的固定逻辑像素参数，并应用虚拟键盘修正。
## 聊天窗口与其他游戏 UI 使用相同的设计坐标，不额外叠加系统安全区。
func _update_layout() -> void:
	## 快速重连会在旧场景退出树时触发一次尺寸变化，此时节点可能已经没有 viewport。
	if not is_inside_tree() or not is_instance_valid(expanded_panel) or not is_instance_valid(collapsed_button):
		return
	var viewport := get_viewport()
	if viewport == null:
		return
	var viewport_size := viewport.get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var is_portrait := viewport_size.y > viewport_size.x
	if expected_channel == ChatManager.Channel.GAME:
		_update_game_layout(viewport_size, is_portrait)
		return
	_update_lobby_layout(viewport_size, is_portrait)


## 根据设备类型选择大厅固定参数；展开窗口与折叠条可以分别调整位置和尺寸。
func _update_lobby_layout(viewport_size: Vector2, is_portrait: bool) -> void:
	var layout := _get_lobby_layout(is_portrait)
	var keyboard_offset := _get_virtual_keyboard_height(viewport_size)
	var expanded_bottom := _get_keyboard_aware_bottom_margin(
		float(layout["expanded_bottom"]),
		keyboard_offset
	)
	_place_bottom_right(
		expanded_panel,
		float(layout["expanded_width"]),
		float(layout["expanded_height"]),
		float(layout["expanded_right"]),
		expanded_bottom
	)
	_place_bottom_right(
		collapsed_button,
		float(layout["collapsed_width"]),
		float(layout["collapsed_height"]),
		float(layout["collapsed_right"]),
		float(layout["collapsed_bottom"]) + keyboard_offset
	)
	_place_bottom_right(
		reopen_button,
		float(layout["hidden_width"]),
		float(layout["hidden_height"]),
		float(layout["hidden_right"]),
		float(layout["hidden_bottom"])
	)


## 返回当前设备对应的大厅固定布局，确保 PC、Pad 和手机横竖屏互不共用参数。
func _get_lobby_layout(is_portrait: bool) -> Dictionary:
	if SessionData.game_ui_type == SessionData.UIType.PC:
		return LOBBY_PC_LAYOUT
	if SessionData.game_ui_type == SessionData.UIType.PAD:
		return LOBBY_PAD_LAYOUT
	return LOBBY_PORTRAIT_LAYOUT if is_portrait else LOBBY_LANDSCAPE_LAYOUT


## 按设备类型应用局内固定逻辑像素参数；PC 与 Pad 使用不同参数表。
func _update_game_layout(viewport_size: Vector2, is_portrait: bool) -> void:
	var layout := _get_game_layout(is_portrait)
	var keyboard_offset := _get_virtual_keyboard_height(viewport_size)
	var expanded_bottom := _get_keyboard_aware_bottom_margin(
		float(layout["expanded_bottom"]),
		keyboard_offset
	)
	_place_bottom_left(
		expanded_panel,
		float(layout["expanded_width"]),
		float(layout["expanded_height"]),
		float(layout["expanded_left"]),
		expanded_bottom
	)
	_place_bottom_left(
		collapsed_button,
		float(layout["collapsed_width"]),
		float(layout["collapsed_height"]),
		float(layout["collapsed_left"]),
		float(layout["collapsed_bottom"]) + keyboard_offset
	)
	_place_bottom_left(
		reopen_button,
		float(layout["hidden_width"]),
		float(layout["hidden_height"]),
		float(layout["hidden_left"]),
		float(layout["hidden_bottom"])
	)
	_place_bottom_left(
		hide_collapsed_button,
		float(layout["hide_width"]),
		float(layout["hide_height"]),
		## 右侧空间不足时只向左收拢隐藏按钮，不改变折叠条或展开窗口的位置。
		minf(
			float(layout["hide_left"]),
			maxf(0.0, viewport_size.x - float(layout["hide_width"]))
		),
		float(layout["hide_bottom"])
	)


## 返回当前设备对应的局内固定布局，避免 PC 和 Pad 的调整互相影响。
func _get_game_layout(is_portrait: bool) -> Dictionary:
	if SessionData.game_ui_type == SessionData.UIType.PC:
		return GAME_PC_LAYOUT
	if SessionData.game_ui_type == SessionData.UIType.PAD:
		return GAME_PAD_LAYOUT
	return GAME_PORTRAIT_LAYOUT if is_portrait else GAME_LANDSCAPE_LAYOUT


## 将控件按指定尺寸放置到 viewport 右下角，不依赖父容器重新排版。
func _place_bottom_right(control: Control, width: float, height: float, right_margin: float, bottom_margin: float) -> void:
	control.anchor_left = 1.0
	control.anchor_top = 1.0
	control.anchor_right = 1.0
	control.anchor_bottom = 1.0
	control.offset_right = -right_margin
	control.offset_bottom = -bottom_margin
	control.offset_left = control.offset_right - width
	control.offset_top = control.offset_bottom - height


## 将控件按指定左边界、尺寸和底部留白放置，供截图标定的局内聊天布局使用。
func _place_bottom_left(control: Control, width: float, height: float, left: float, bottom_margin: float) -> void:
	control.anchor_left = 0.0
	control.anchor_top = 1.0
	control.anchor_right = 0.0
	control.anchor_bottom = 1.0
	control.offset_left = left
	control.offset_right = left + width
	control.offset_bottom = -bottom_margin
	control.offset_top = control.offset_bottom - height


## 判断当前 UI 配置是否需要跟随系统虚拟键盘避让；手机和 Pad 都可能使用屏幕键盘。
func _uses_virtual_keyboard_avoidance() -> bool:
	return (
		SessionData.game_ui_type == SessionData.UIType.MOBILE
		or SessionData.game_ui_type == SessionData.UIType.PAD
	)


## 键盘隐藏时使用设备布局的固定底部距离；键盘显示时改用键盘高度，使窗口底边贴住键盘上沿。
## 不把两者相加，避免原有固定偏移在键盘上方形成额外空隙。
func _get_keyboard_aware_bottom_margin(default_bottom: float, keyboard_offset: float) -> float:
	if keyboard_offset > 0.5:
		return keyboard_offset
	return default_bottom


## 将手机或 Pad 的虚拟键盘物理像素高度换算为 viewport 逻辑像素；PC 和收起状态返回零。
func _get_virtual_keyboard_height(viewport_size: Vector2) -> float:
	if DisplayServer.get_name() == "headless" or not _uses_virtual_keyboard_avoidance() or not _is_expanded:
		return 0.0
	var keyboard_height := DisplayServer.virtual_keyboard_get_height()
	var screen_height := DisplayServer.screen_get_size().y
	var native_offset := 0.0
	if keyboard_height > 0 and screen_height > 0:
		native_offset = float(keyboard_height) * viewport_size.y / float(screen_height)
	## iOS Safari 通常不实现 Godot 所依赖的 Virtual Keyboard API，需使用 visualViewport 计算回退值。
	## 取两者较大值可保留 Android/原生平台现有行为，同时避免网页端接口返回零时失去避让。
	return maxf(native_offset, _get_web_visual_viewport_keyboard_offset(viewport_size))


## 清除本次键盘避让缓存；展开、收起和网络重置时都必须重新建立网页端基准。
func _reset_keyboard_avoidance_state() -> void:
	_last_virtual_keyboard_offset = -1.0
	_clear_web_keyboard_baseline()


## 清除网页端本次输入的采样数据，使保持聊天展开后的下一次点击能够重新建立键盘基准。
func _clear_web_keyboard_baseline() -> void:
	_web_visual_viewport_baseline_height = -1.0
	_web_canvas_baseline_height = -1.0
	_web_godot_viewport_baseline_height = -1.0


## 在软键盘弹出前记录网页可视高度、Canvas 高度和 Godot 逻辑高度。
## 网页根容器和 Canvas 尺寸保持固定，键盘只改变 visualViewport，因而只需移动聊天窗口。
func _capture_web_visual_viewport_baseline() -> void:
	if not OS.has_feature("web"):
		return
	var viewport := get_viewport()
	if viewport == null:
		return
	var metrics := _get_web_visual_viewport_metrics()
	if metrics.is_empty():
		return
	_web_visual_viewport_baseline_height = float(metrics["visual_height"])
	_web_canvas_baseline_height = float(metrics["canvas_height"])
	_web_godot_viewport_baseline_height = viewport.get_visible_rect().size.y


## 返回网页端当前 visualViewport 与 Canvas 高度；非网页平台返回空字典。
func _get_web_visual_viewport_metrics() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var metrics_json = JavaScriptBridge.eval("""
		(() => {
			const visualViewport = window.visualViewport;
			const canvas = document.querySelector('canvas');
			if (!visualViewport || !canvas) return '';
			const canvasRect = canvas.getBoundingClientRect();
			return JSON.stringify({
				visual_height: visualViewport.height,
				canvas_height: canvasRect.height
			});
		})()
	""")
	if metrics_json == null or str(metrics_json).is_empty():
		return {}
	var parsed_metrics = JSON.parse_string(str(metrics_json))
	if typeof(parsed_metrics) != TYPE_DICTIONARY:
		return {}
	return parsed_metrics


## 使用聚焦前后的 visualViewport 高度差计算网页键盘高度。
## 该数值不受 iPad Safari 自动滚动整个页面的影响，再按聚焦前的 Canvas 比例换算为 Godot 逻辑像素。
func _get_web_visual_viewport_keyboard_offset(viewport_size: Vector2) -> float:
	if (
		not OS.has_feature("web")
		or _web_visual_viewport_baseline_height < 0.0
		or _web_canvas_baseline_height <= 0.0
		or _web_godot_viewport_baseline_height <= 0.0
	):
		return 0.0
	var metrics := _get_web_visual_viewport_metrics()
	if metrics.is_empty():
		return 0.0
	var keyboard_css_height := maxf(
		0.0,
		_web_visual_viewport_baseline_height - float(metrics["visual_height"])
	)
	if keyboard_css_height <= 0.0:
		return 0.0
	return (
		keyboard_css_height
		* _web_godot_viewport_baseline_height
		/ _web_canvas_baseline_height
	)
