class_name PlanetConfig
extends Resource

#==========配置属性=============
@export var nanme:String
@export var planet_type:Enums.PlanetType
@export var icon : Texture2D
@export var map_size:Vector2
@export var color: Color
#============常数=============
const PLANET_CYCLE:Array[Enums.PlanetType] =[
	Enums.PlanetType.BLUE,
	Enums.PlanetType.RED,
	Enums.PlanetType.ORANGE,
	Enums.PlanetType.YELLOW,
	Enums.PlanetType.BROWN,
	Enums.PlanetType.GREY,
	Enums.PlanetType.WHITE,
]
