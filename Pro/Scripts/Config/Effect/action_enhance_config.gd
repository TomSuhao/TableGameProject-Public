class_name ActionEnhanceConfig
extends BaseEffectConfig
#========枚举========
enum ActionEnhanceType{
	TERRA,
	FAST_GAIA,
	RANGE,
	UPGRADE,
	ADVANCE,
}
@export var action_enhance:Dictionary[ActionEnhanceType,int]
@export var target_building_type:Enums.BuildingType

func _init() -> void:
	effect_type = EffectType.ACTION_ENHANCE

func get_build_enhance(ctx:BuildSystem.BuildCostContext):
	for type in  action_enhance:
		match type:
			ActionEnhanceType.TERRA:
				ctx.terra_free = action_enhance[type]
				ctx.building_type = Enums.BuildingType.MINER
			ActionEnhanceType.RANGE:
				ctx.range_increase = action_enhance[type]
			ActionEnhanceType.FAST_GAIA:
				ctx.fast_gaia = true
				ctx.building_type = Enums.BuildingType.GAIAFORMER
			ActionEnhanceType.UPGRADE:
				ctx.building_free = true
				ctx.building_type = target_building_type
func get_advance_enhance(ctx:ResearchSystem.AdvanceCostContext):
	for type in  action_enhance:
		if type == ActionEnhanceType.ADVANCE:
			ctx.advance_free = true

func get_action_ehance()->ActionEnhanceType:
	for type in action_enhance:
		return type
	return -1
