class_name BoosterConfig
extends Resource

@export var id:int
@export var name:String
@export var booster_type:Enums.BoosterType
@export var effect_config:Array[BaseEffectConfig]
@export var icon:Texture2D

#==========核心函数============
func get_income()->Dictionary[Enums.IncomeType,int]:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.INCOME_EFFECT:
			effect = effect as IncomeEffectConfig
			return effect.get_income()
	return {}
