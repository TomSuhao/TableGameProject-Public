class_name SpecialActionConfig
extends BaseEffectConfig

#==========配置属性===============
@export var special_action_type:Enums.SpecialActionType

func _init() -> void:
	effect_type = EffectType.SPECIAL_ACTION
