class_name FactionConfig
extends Resource

@export var id:int
@export var name:String
@export_multiline var description:String
@export var faction_type:Enums.FactionType
@export var planetary_institue:PlanetaryInstitueConfig
@export var terraforming_board:TerraformingBoardConfig
@export var building_board:BuildingBoardConfig
@export var facton_ability:Array[AbilityConfig]
@export var icon:Texture2D
#==========核心函数================
func get_base_building(target_building:Enums.BuildingType)->Enums.BuildingType:
	match target_building:
		Enums.BuildingType.TRADING_CENTER:
			return Enums.BuildingType.MINER
		Enums.BuildingType.RESEARCH_LAB:
			return Enums.BuildingType.TRADING_CENTER
		Enums.BuildingType.ACADEMIES_LEFT:
			return building_board.academies_base_building
		Enums.BuildingType.ACADEMIES_RIGHT:
			return building_board.academies_base_building
		Enums.BuildingType.PLANETARY_INSTITUE:
			return building_board.planetary_institue_base_building
		Enums.BuildingType.MINER:
			return Enums.BuildingType.GAIAFORMER
	return Enums.BuildingType.MINER 

func get_faction_color()->Color:
	return terraforming_board.color

func get_base_resource()->Dictionary[Enums.ResourceType,int]:
	return building_board.base_resource

func get_base_income()->Dictionary[Enums.IncomeType,int]:
	return building_board.base_income

func get_base_power()->Dictionary[Enums.PowerArea,int]:
	return building_board.base_power

func get_gaia_return_area()->Enums.PowerArea:
	return building_board.gaia_return_area

func get_green_cost()->int:
	return terraforming_board.green_value

func get_home_planet()->Enums.PlanetType:
	return terraforming_board.home_planet

func get_start_building_count()->int:
	for building in building_board.free_building_placed:
		return building_board.free_building_placed[building]
	return 2
func get_start_building_type()->Enums.BuildingType:
	for building in building_board.free_building_placed:
		return building
	return Enums.BuildingType.MINER
func get_terraforming_type()->Enums.TerraformingType:
	return terraforming_board.terra_type
