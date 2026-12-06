##条件得分效果方式配置类（也包含条件获得资源）
class_name  ScoreEffectConfig
extends BaseEffectConfig
#==========枚举===================
##获得方式
enum GainType{
	PASS,
	EACH,
	IMMEDIATELY
}
##触发条件
enum ConditionType{
	MINER,
	TRADING_CENTER,
	RESEARCH_LAB,
	BIG_BUILDING,
	GAIAFORMER,
	GREEN,
	PINK,
	ADVANCE,
	FEDERATION,
	TERRA,
	NEW_TYPE,
	NEW_SECTOR_AND_DEEPSPACE,
	TYPE,
	DEEPSPACE,
	SECTOR,
	SATELLITE,
	BUILDING,
	BUILDING_IN_FEDERATION,
	QIC_ACTION,
	TECH_TILE,
	STANDARD_TECH_TILE,
	ADVANCED_TECH_TILE,
	LEVELS_ABOVE_3,
	GAIA_LEVEL,
	SCI_LEVEL,
	ECO_LEVEL,
	BIG_BUILDING_DISTANCE,
	MINER_OCCUPY
}
#===========配置属性===============
@export var condition:ConditionType
@export var way:GainType
@export var resource_type:Enums.IncomeType
@export var count_value:int
@export var base_value:int

func _init() -> void:
	effect_type = EffectType.SCORE_EFFECT
