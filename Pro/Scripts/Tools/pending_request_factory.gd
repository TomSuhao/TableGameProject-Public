class_name PendingRequestFactory
##=========枚举=============
enum PendingRequestType{
	EFFECT,
	COVER_TECH_TILE,
	PASSIVE_CHARGE,
	POWER_INCOME,
	CHOOSE_BOOSTER,
	SPECIAL_ACTION,
	FACTION_ABILITY,
}
static func create_source_context(id:int,source_type:Enums.PendingSourceType,type:int,level:int = 5,special_first:bool = true)->Dictionary:
	return {
		"player_id":id,
		"source_type":source_type,
		"type":type,
		"level":level,
		"first":special_first,
	}
static func creat_effect_pending_request(source:Dictionary,effect_type:BaseEffectConfig.EffectType,effect_subtype:int)->Dictionary:
	return {
		"request_type":PendingRequestType.EFFECT,
		"effect_type":effect_type,
		"effect_subtype":effect_subtype,
		"source":source,
	}
static func create_cover_tech_tile_pending_request(source:Dictionary)->Dictionary:
	return {
		"request_type":PendingRequestType.COVER_TECH_TILE,
		"source":source,
	}
static func create_passive_charge_pending_request(source:Dictionary,value:int)->Dictionary:
	return {
		"request_type":PendingRequestType.PASSIVE_CHARGE,
		"source":source,
		"value":value
	}
static func create_power_income_pending_request(source:Dictionary,value:Array[Vector2i])->Dictionary:
	return {
		"request_type":PendingRequestType.POWER_INCOME,
		"source":source,
		"value":value
	}
static func create_choose_booster_pending_request(source:Dictionary)->Dictionary:
	return {
		"request_type":PendingRequestType.CHOOSE_BOOSTER,
		"source":source,
	}
static func create_special_action_pending_request(source:Dictionary,special_action:Enums.SpecialActionType)->Dictionary:
	return{
		"request_type":PendingRequestType.SPECIAL_ACTION,
		"source":source,
		"special_action_type":special_action
	}
static func create_faction_ability_pending_request(source:Dictionary,ability_id:int,param:Dictionary)->Dictionary:
	return{
		"request_type":PendingRequestType.FACTION_ABILITY,
		"source":source,
		"ability_id":ability_id,
		"param":param
	}
