class_name ActionGainConfig
extends BaseEffectConfig
#========枚举========
@export var action_gain: ActionConfig

func _init() -> void:
	effect_type = EffectType.ACTION_GAIN
