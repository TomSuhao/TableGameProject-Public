##建筑配置类实例化生成各种建筑
class_name BuildingConfig
extends Resource
#=================核心属性====================
@export var building_type : Enums.BuildingType
@export var name: String
@export var power:int
@export var amount:int
@export var cost :Dictionary[Enums.ResourceType,int]
@export var icon:Texture2D
@export var map_size:Vector2
#===============核心函数==================
#获取建筑数量
func get_building_isbuild_array()->Array:
	var array : Array[bool] = []
	for n in amount:
		array.append(false)
	return array
	
