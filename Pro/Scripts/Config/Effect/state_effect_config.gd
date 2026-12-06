class_name StateEffectConfig
extends BaseEffectConfig
#========常数=========
const HIGHEST_TERRA_LEVEL = 3
const LOWEREST_NAVI_LEVEL = 0
const HIGHEST_GAIA_COST = 6
const LOWEST_BIG_BUILDING_POWER_ADD = 0
#========枚举========
enum StateEffectType{
	TERRAFORMING,
	NAVIGATION,
	GAIA_COST,
	BIG_BUILDING_POWER,
}
@export var state_type:Dictionary[StateEffectType,int]

func _init() -> void:
	effect_type = EffectType.STATE_EFFECT

func get_navi_level()->int:
	if state_type.has(StateEffectType.NAVIGATION):
		return state_type[StateEffectType.NAVIGATION]
	else:
		return LOWEREST_NAVI_LEVEL

func get_terra_level()->int:
	if state_type.has(StateEffectType.TERRAFORMING):
		return state_type[StateEffectType.TERRAFORMING]
	else:
		return HIGHEST_TERRA_LEVEL
func get_gaia_cost()->int:
	if state_type.has(StateEffectType.GAIA_COST):
		return state_type[StateEffectType.GAIA_COST]
	else:
		return HIGHEST_GAIA_COST
func get_big_building_power_add()->int:
	if state_type.has(StateEffectType.BIG_BUILDING_POWER):
		return state_type[StateEffectType.BIG_BUILDING_POWER]
	else:
		return LOWEST_BIG_BUILDING_POWER_ADD
