##作为所有效果的基类
class_name BaseEffectConfig
extends Resource
#=========枚举=============
enum EffectType{
	RESOURCE_GAIN,
	INCOME_EFFECT,
	SCORE_EFFECT,
	STATE_EFFECT,
	ACTION_ENHANCE,
	SPECIAL_AWARD,
	SPECIAL_MINER,
	SPECIAL_ACTION,
	ACTION_GAIN,
	UNLOCK_ABILITY,
}
#==========配置属性===============
var effect_type:EffectType
