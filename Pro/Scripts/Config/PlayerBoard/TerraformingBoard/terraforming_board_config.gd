##改造和母星颜色面板配置类
##包含改造类型（母星类型：更据母星拓展0123星球改造，统一类型：全部为一个数值，玩家类型：选择的玩家3，未选择的2
class_name TerraformingBoardConfig
extends Resource

@export var id:int
@export var description:String
@export var terra_type:Enums.TerraformingType
@export var home_planet:Enums.PlanetType
@export var same_value:int
@export var green_value:int
@export var color:Color
