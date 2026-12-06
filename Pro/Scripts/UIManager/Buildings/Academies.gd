class_name Academies
extends Buildings

func _init(id:int,num:int) -> void:
	num = clamp(num,1,2)
	m_num=num
	m_id = id
	m_power=3
	m_cost=Vector2i(6,6)
	texture = load("res://Assets/buildings/academines.png")
	scale = Vector2(0.7,0.7)

func get_type()->Enums.BuildingType:
	
	return Enums.BuildingType.ACADEMIES_LEFT
