class_name AdditionTechBoardConfig
extends Resource


#================配置属性
@export var name:String
@export var board_type:Enums.AdditionTechBoardType
@export var value:int
@export var icon:Texture2D

#============核心函数==========
func is_satisfy_condition(player:PlayerState)->bool:
	if board_type == Enums.AdditionTechBoardType.ENTER_SPACESHIP:
		if player.spaceship.size()< value:
			return false
	elif board_type == Enums.AdditionTechBoardType.SCORING:
		if player.get_resource_count(Enums.ResourceType.VP) < value:
			return false
	return true
