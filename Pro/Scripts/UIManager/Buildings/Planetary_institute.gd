class_name Planetary_institute
extends Buildings

func _init(id:int,num:int) -> void:
	num = clamp(num,1,1)
	m_num=num
	m_id = id
	m_power=3
	m_cost=Vector2i(6,4)
	texture = load("res://Assets/buildings/planetry_institute.png")
	scale = Vector2(0.6,0.6)

func get_type()->Enums.BuildingType:
	
	return Enums.BuildingType.PLANETARY_INSTITUE
