class_name SpecialAwardConfig
extends BaseEffectConfig
#========枚举========
@export var special_award:Enums.SpecialGainType

func _init() -> void:
	effect_type = EffectType.SPECIAL_AWARD
