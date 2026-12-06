##interspace配置类
class_name InterspaceConfig
extends Resource
#==========配置属性=============
@export var number:int ##唯一id
@export var tile_type:Enums.TileType
@export var spaceship_type:Enums.SpaceshipType
@export var planet_type:Enums.PlanetType
#============常量===============
##中心位置map坐标
const  POSITION = [
	Vector2i(-3,0),
	Vector2i(-2,-3),
	Vector2i(0,-4),
	Vector2i(2,-2),
	Vector2i(5,-3),
	Vector2i(7,-1),
	Vector2i(6,2),
	Vector2i(4,3),
	Vector2i(2,1),
	Vector2i(-1,2),
]
