class_name IncomeEffectConfig
extends BaseEffectConfig
#========枚举========
@export var income:Dictionary[Enums.IncomeType,int]

func _init() -> void:
	effect_type = EffectType.INCOME_EFFECT

func get_income()->Dictionary[Enums.IncomeType,int]:
	return income
func get_power_income_array()->Array[Vector2i]:
	var array:Array[Vector2i]
	for type in income:
		if type == Enums.IncomeType.CHARGE_POWER or type == Enums.IncomeType.GAIN_POWER1 or type == Enums.IncomeType.GAIN_POWER3:
			array.append(Vector2i(type,income[type]))
	return array
