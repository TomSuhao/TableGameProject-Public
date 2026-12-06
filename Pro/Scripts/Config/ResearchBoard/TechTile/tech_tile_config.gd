##科技板配置类
class_name TechTileConfig
extends Resource
#========枚举================


#===========配置属性=================
@export var id:int
@export var name:String
@export var tech_tile_type:Enums.TechTileType
@export var tech_tile_area:Enums.TechTileArea
@export var effect_config:Array[BaseEffectConfig]
@export var icon:Texture2D

func get_navi_level()->int:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.STATE_EFFECT:
			effect = effect as StateEffectConfig
			return effect.get_navi_level()
	return 0
func get_big_building_power_add()->int:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.STATE_EFFECT:
			effect = effect as StateEffectConfig
			return effect.get_big_building_power_add()
	return 0
func get_build_enhance(ctx:BuildSystem.BuildCostContext):
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
			effect = effect as SpecialMinerConfig
			effect.get_build_enhance(ctx)

func get_income()->Dictionary[Enums.IncomeType,int]:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.INCOME_EFFECT:
			effect = effect as IncomeEffectConfig
			return effect.get_income()
	return {}
