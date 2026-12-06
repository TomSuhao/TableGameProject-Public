extends Camera2D
const MIN_ZOOM:Vector2 = Vector2(0.4,0.4)
const MAX_ZOOM:Vector2 = Vector2(1.5,1.5)
const ZOOM_SPEED:float = 0.05
const ZOOM_SENSITIVITY:float = 0.5
var touch_points:Dictionary[int,Vector2]
func _ready() -> void:
	get_tree().root.size_changed.connect(_on_screen_resized)
	_on_screen_resized()
	zoom = Vector2(0.9,0.9)#0.68
	if SessionData.game_ui_type == SessionData.UIType.MOBILE:
		if SessionData._is_portrait():
			zoom = Vector2(0.75,0.75)
		else:
			zoom = Vector2(0.65,0.65)
	elif SessionData.game_ui_type == SessionData.UIType.PAD:
		zoom = Vector2(0.70,0.70)
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_points[event.index] = event.position
		else:
			touch_points.erase(event.index)
	elif event is InputEventScreenDrag:
		if touch_points.has(event.index):
			touch_points[event.index] = event.position
			
			if touch_points.size() == 2:
				var keys = touch_points.keys()
				var pos1 = touch_points[keys[0]]
				var pos2 = touch_points[keys[1]]
			
				var current_distance = pos1.distance_to(pos2)
				var prev_pos1 = pos1
				var prev_pos2 = pos2
				
				if keys[0] == event.index:
					prev_pos1 -= event.relative
				elif keys[1] == event.index:
					prev_pos2 -= event.relative
					
				var previous_distance = prev_pos1.distance_to(prev_pos2)
				 # C. 防御性检查并计算缩放比例
				if previous_distance > 0:
					# 如果手指在张开，ratio > 1；如果手指在捏合，ratio < 1
					var zoom_ratio = current_distance / previous_distance
					# Godot 中 Camera2D 的 zoom 越大，画面放得越大
					var new_zoom = self.zoom * pow(zoom_ratio, ZOOM_SENSITIVITY)
					
					# D. 限制缩放的极值，并应用给相机
					zoom = new_zoom.clamp(MIN_ZOOM, MAX_ZOOM)
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed():
			var current_zoom = zoom
			
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				current_zoom += Vector2(ZOOM_SPEED,ZOOM_SPEED)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				current_zoom -= Vector2(ZOOM_SPEED,ZOOM_SPEED)
			
			zoom = current_zoom.clamp(MIN_ZOOM,MAX_ZOOM)
	
func _on_screen_resized():
	return
	var viewport_width = get_viewport().get_visible_rect().size.x
	var target_x =  1400-viewport_width/2.0
	position.x = target_x
