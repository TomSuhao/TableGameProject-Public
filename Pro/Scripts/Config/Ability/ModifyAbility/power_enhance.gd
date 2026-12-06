##超心能量豆2倍能力
extends AbilityConfig

@export var power_value:int

func modify_power_value(ctx:ResourceSystem.PowerValueContext):
	ctx.normal_value = power_value
