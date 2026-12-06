extends AbilityConfig

@export var condtion:ScoreEffectConfig.ConditionType
@export var gain:Dictionary[Enums.IncomeType,int]

func apply_trigger_award(player:PlayerState,trigger_type:ScoreEffectConfig.ConditionType):
	if trigger_type == condtion:
		for resource in gain:
			ResourceSystem.apply_gain_resource(player,resource,gain[resource],Enums.ScoringType.FACTION_ABILITY)
