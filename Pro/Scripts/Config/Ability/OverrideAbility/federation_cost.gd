extends AbilityConfig

@export var cost:Enums.ResourceType

func override_federation_cost_type()->bool:
	return true
