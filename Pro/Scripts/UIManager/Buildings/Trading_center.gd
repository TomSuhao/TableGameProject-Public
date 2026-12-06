class_name Trading_center
extends Buildings

func _init(id:int,num:int) -> void:
	num = clamp(num,1,4)
	m_num=num
	m_id = id
	m_power=2
	m_cost=Vector2i(3,2)
	texture = load("res://Assets/buildings/trading_center.png")
	scale = Vector2(0.7,0.7)
func get_cost()-> Vector2i:
	if isNeiboring:
		return m_cost
	else:
		return Vector2i(3,2)

func get_type()->Enums.BuildingType:
	
	return Enums.BuildingType.TRADING_CENTER
