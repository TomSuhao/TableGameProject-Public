class_name Gaiaformer
extends Buildings


func _init(id:int,num:int) -> void:
	num = clamp(num,1,8)
	m_num=num
	m_id = id
	texture = load("res://Assets/buildings/gaia.png")
	scale = Vector2(0.8,0.8)
	

func get_type()->Enums.BuildingType:
	
	return Enums.BuildingType.GAIAFORMER
