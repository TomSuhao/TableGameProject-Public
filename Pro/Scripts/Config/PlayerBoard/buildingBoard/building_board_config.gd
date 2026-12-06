##建筑面板配置类
##包含玩家基础资源数量，资源上限，基础收入，建筑收入，建筑升级树，以及免费建造建筑数量和类型
class_name BuildingBoardConfig
extends Resource

@export var id:int
@export var description:String
@export var base_resource:Dictionary[Enums.ResourceType,int]
@export var base_power:Dictionary[Enums.PowerArea,int]
@export var base_income:Dictionary[Enums.IncomeType,int]
@export var miner_income:Dictionary[Enums.IncomeType,Array]
@export var trading_center_income:Dictionary[Enums.IncomeType,Array]
@export var research_lab_income:Dictionary[Enums.IncomeType,Array]
@export var academies_income:Dictionary[Enums.IncomeType,int]
@export var academies_aciton:ActionConfig
@export var planetary_institue_income:Dictionary[Enums.IncomeType,int]
@export var academies_base_building:Enums.BuildingType
@export var planetary_institue_base_building:Enums.BuildingType
@export var free_building_placed:Dictionary[Enums.BuildingType,int]
@export var gaia_return_area:Enums.PowerArea
@export var miner_income_icon:Texture2D
@export var trading_center_income_icon:Texture2D
@export var research_lab_income_icon:Texture2D
@export var academies_income_icon:Texture2D
@export var planetary_institue_income_icon:Texture2D
