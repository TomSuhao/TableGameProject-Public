class_name Research_lab
extends Buildings

func _init(id:int,num:int) -> void:
	num = clamp(num,1,3)
	m_num=num
	m_id = id
	m_power=2
	m_cost=Vector2i(5,3)
	texture = load("res://Assets/buildings/research_lab.png")
	scale = Vector2(0.6,0.6)
func get_type()->Enums.BuildingType:
	
	return Enums.BuildingType.RESEARCH_LAB
