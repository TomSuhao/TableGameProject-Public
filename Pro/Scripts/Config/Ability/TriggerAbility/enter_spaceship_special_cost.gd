extends AbilityConfig

@export var special_cost:Dictionary[Enums.SpecialCostType,int]

func validate_enterspace_addition_cost(player:PlayerState)->bool:
	for type in special_cost:
		if not ResourceSystem.validate_special_cost(player,type,special_cost[type]):
			return false
	return true

func execute_enterspace_addtion_cost(player:PlayerState)->bool:
	for type in special_cost:
		if not ResourceSystem.apply_special_cost(player,type,special_cost[type]):
			return false
	return true
