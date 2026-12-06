##10个板块配置类
class_name SectorConfig
extends Resource
#===========配置属性===========
@export var planets : Dictionary[Vector2i,Enums.PlanetType] ##key：axial坐标系下相对于中心点的坐标 value：PlanetType
@export var number: int ##唯一id

#===========常量============
const OUTSIDE_POSITION = [
	Vector2i(-5,-2),
	Vector2i(-2,-6),
	Vector2i(3,-5),
	Vector2i(7,-4),
	Vector2i(9,1),
	Vector2i(6,5),
	Vector2i(1,4),
	Vector2i(-3,3),
]

const CENTER_POSITION = [
	Vector2i(0,-1),
	Vector2i(4,0),
]
##10个板块的中心位置map坐标，前两2元素为中心位置，只有1-4板块可以占据
const POSITION = [
	Vector2i(0,-1),
	Vector2i(4,0),
	Vector2i(-5,-2),
	Vector2i(-2,-6),
	Vector2i(3,-5),
	Vector2i(7,-4),
	Vector2i(9,1),
	Vector2i(6,5),
	Vector2i(1,4),
	Vector2i(-3,3),
]
