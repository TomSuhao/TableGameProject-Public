class_name SpaceshipBoardConfig
extends Resource
#===========核心属性===========
@export var id:int
@export var description:String
@export var spaceship_name:Array[String]
@export var reach_award:Array[Dictionary]##key:enums.incometype value:int
@export var gaia_federation_action:Array[ActionConfig]
@export var eridani_empire_action:Array[ActionConfig]
@export var vokron_directorate_action :Array[ActionConfig]
@export var nautilaks_action:Array[ActionConfig]
@export var artifacts_slot:int

#==========核心函数============
func get_reach_award(num:int)->Dictionary[Enums.IncomeType,int]:
	var array:Dictionary[Enums.IncomeType,int]
	if num>=1 and num<=reach_award.size():
		for income in reach_award[num-1]:
			array[income] = reach_award[num-1][income]
	return array
