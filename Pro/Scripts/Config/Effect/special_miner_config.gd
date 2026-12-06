class_name SpecialMinerConfig
extends BaseEffectConfig

#=============枚举================
##矿场放置位置类型
enum MinerPlaceType{
	ANY_PLANET,
	ON_SPACE,
	ON_BOARD,
	SPECIFIC_PLANET
}

#=============配置属性=============
@export var place_type:MinerPlaceType
@export var building_type:Enums.BuildingType
@export var range_increase:int
@export var terra_free:int
@export var miner_free:bool
@export var specific_planet_type:Enums.PlanetType

func _init() -> void:
	effect_type = EffectType.SPECIAL_MINER

func get_build_enhance(ctx:BuildSystem.BuildCostContext):
	ctx.building_free = miner_free
	ctx.terra_free = terra_free
	ctx.building_type = building_type
	ctx.specific_planet = specific_planet_type
	ctx.place_type = place_type
	ctx.range_increase =range_increase
