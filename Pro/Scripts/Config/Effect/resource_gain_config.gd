class_name ResourceGainConfig
extends BaseEffectConfig
#========枚举========
@export var resource_gain:Dictionary[Enums.IncomeType,int]

func _init() -> void:
	effect_type = EffectType.RESOURCE_GAIN
