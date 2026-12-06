class_name ResearchLevelConfig
extends Resource

@export var id:int
@export var name:String
@export var research_type:Enums.ResearchType
@export var effect_config:Array[BaseEffectConfig]
@export var icon:Texture2D

func get_navi_level()->int:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.STATE_EFFECT:
			effect = effect as StateEffectConfig
			return effect.get_navi_level()
	return 0

func get_terra_level()->int:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.STATE_EFFECT:
			effect = effect as StateEffectConfig
			return effect.get_terra_level()
	return 3
func get_gaia_cost()->int:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.STATE_EFFECT:
			effect = effect as StateEffectConfig
			return effect.get_gaia_cost()
	return 6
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
