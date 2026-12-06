class_name Buildings
extends Sprite2D


var m_power : int
var m_cost : Vector2i
var m_id:int
var m_num:int
var isBuild = false
var isNeiboring = true

func get_cost()-> Vector2i:
	return m_cost

func get_type()->Enums.BuildingType:
	return Enums.BuildingType

func set_Color(color:Color):
	set_modulate(color)

static func new_building(type:Enums.BuildingType)->Buildings:
	var building:Buildings
	match type:
		Enums.BuildingType.MINER:
			building = Miner.new(0,0)
		Enums.BuildingType.LOSTMINER:
			building = Miner.new(0,0)
		Enums.BuildingType.TRADING_CENTER:
			building = Trading_center.new(0,0)
		Enums.BuildingType.RESEARCH_LAB:
			building = Research_lab.new(0,0)
		Enums.BuildingType.ACADEMIES_LEFT:
			building = Academies.new(0,0)
		Enums.BuildingType.ACADEMIES_RIGHT:
			building = Academies.new(0,0)
		Enums.BuildingType.PLANETARY_INSTITUE:
			building = Planetary_institute.new(0,0)
		Enums.BuildingType.GAIAFORMER:
			building = Gaiaformer.new(0,0)
	return building
