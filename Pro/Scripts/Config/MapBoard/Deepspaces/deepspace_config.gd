##深空板块配置类
##注意：因为深空板块没有中心坐标，将3个坐标都放大了3倍，取了放大后的中心为坐标，配置时需要缩小
##注意：对比实物时数字朝上，1为灰色 2为黑色
class_name DeepspaceConfig
extends Resource
#===========核心属性===========
@export var planets_1 : Dictionary[Vector2i,Enums.PlanetType] ##key：axial坐标系下相对于中心点的坐标 value：PlanetType
@export var planets_2 : Dictionary[Vector2i,Enums.PlanetType] ##key：axial坐标系下相对于中心点的坐标 value：PlanetType
@export var number: int ##唯一id
#===============常量============
##方向向下在前4，向上在后4，为放大3倍后的中心map坐标
const  POSITION = [
	Vector2i(1,-9),
	Vector2i(5,-8),
	Vector2i(-7,2),
	Vector2i(10,5),
	Vector2i(-6,-6),
	Vector2i(11,-3),
	Vector2i(-1,7),
	Vector2i(3,8),
]
#==============核心函数===========
##返回正反面的深空地图，1为正面，2为反面
func get_planet(num:int)->Dictionary:
	if num==0:
		return planets_1
	else:
		return planets_2
