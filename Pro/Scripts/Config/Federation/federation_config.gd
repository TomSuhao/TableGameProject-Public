##城邦片配置类
class_name FederationConfig
extends Resource
#============枚举=================
##城邦片

#=============配置属性==============
@export var id:int
@export var federation_type:Enums.FederationType
@export var name:String
@export var is_available:bool
@export var effect_config:Array[BaseEffectConfig]
@export var amount:int
@export var federation_area:Enums.FederationArea
@export var icon:Texture2D
@export var icon_back:Texture2D
#========核心函数==============
func get_build_enhance(ctx:BuildSystem.BuildCostContext):
	for effect in effect_config:
		if effect.effect_type == BaseEffectConfig.EffectType.SPECIAL_MINER:
			effect = effect as SpecialMinerConfig
			effect.get_build_enhance(ctx)
