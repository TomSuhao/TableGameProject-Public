extends AbilityConfig

@export var discount_value:int

func modify_federation_power(standard_num:int)->int:
	return standard_num - discount_value
