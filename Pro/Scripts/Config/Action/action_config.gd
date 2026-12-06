class_name ActionConfig
extends Resource

#=========配置属性===============
@export var id:int
@export var action_type:Enums.ActionType
@export var is_qic_action:bool
@export var name:String
@export var action_area:Enums.ActionArea
@export var cost:Dictionary[Enums.ResourceType,int]
@export var effect_config:Array[BaseEffectConfig]
@export var icon:Texture2D
#==========核心函数================
func get_build_enhance(ctx:BuildSystem.BuildCostContext):
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.ACTION_ENHANCE:
			effect = effect as ActionEnhanceConfig
			effect.get_build_enhance(ctx)
		elif effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
			effect = effect as SpecialMinerConfig
			effect.get_build_enhance(ctx)
func get_target_building()->Enums.BuildingType:
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.ACTION_ENHANCE:
			effect = effect as ActionEnhanceConfig
			return effect.target_building_type
	return Enums.BuildingType.MINER
func get_advance_enhance(ctx:ResearchSystem.AdvanceCostContext):
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.ACTION_ENHANCE:
			effect = effect as ActionEnhanceConfig
			effect.get_advance_enhance(ctx)
			
func get_action_cost()->Dictionary[Enums.ResourceType,int]:
	return cost
