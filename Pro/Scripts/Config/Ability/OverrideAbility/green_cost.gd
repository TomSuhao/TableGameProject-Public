extends AbilityConfig

@export var cost_type:Enums.ResourceType

func override_green_cost_type()->bool:
	return true
