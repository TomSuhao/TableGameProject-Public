class_name UnloackAbilityConfig
extends BaseEffectConfig
#========枚举========
@export var unlock_ability:AbilityConfig

func _init() -> void:
	effect_type = EffectType.UNLOCK_ABILITY
