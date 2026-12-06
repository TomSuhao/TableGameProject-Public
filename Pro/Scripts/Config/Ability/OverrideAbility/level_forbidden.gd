extends AbilityConfig

@export var level:Enums.ResearchType

func override_advance_level(type:Enums.ResearchType)->bool:
	if level == type:
		return true
	return false
