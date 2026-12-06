class_name ResearchBoardConfig
extends Resource

#========配置属性===================
@export var id:int
@export var description:String
@export var research_name:Array[String]
@export var reach_level_3_award:Dictionary[Enums.IncomeType,int]
@export var terreforming_level:Array[ResearchLevelConfig]
@export var navigation_level:Array[ResearchLevelConfig]
@export var qic_level:Array[ResearchLevelConfig]
@export var gaiaProject_level:Array[ResearchLevelConfig]
@export var economy_level:Array[ResearchLevelConfig]
@export var science_level:Array[ResearchLevelConfig]

#==========查询函数=================
func get_level_tech(research_type:Enums.ResearchType,level:int)->ResearchLevelConfig:
	match research_type:
		Enums.ResearchType.TERRAFORMING:
			return terreforming_level[clampi(level,0,5)]
		Enums.ResearchType.NAVIGATION:
			return navigation_level[clampi(level,0,5)]
		Enums.ResearchType.ARTIFICIAL_INTELLIGENCE:
			return qic_level[clampi(level,0,5)]
		Enums.ResearchType.GAIA_PROJECT:
			return gaiaProject_level[clampi(level,0,5)]
		Enums.ResearchType.ECONOMY:
			return economy_level[clampi(level,0,5)]
		Enums.ResearchType.SCIENCE:
			return science_level[clampi(level,0,5)]
	return null
func get_level_uperlimit()->int:
	return terreforming_level.size()-1
