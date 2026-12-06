##利爪脑石能力
extends AbilityConfig

@export var power_value:int

func on_unlock(player:PlayerState,game:GameState):
	player.add_power(Enums.PowerArea.POWER1,1,PlayerState.PowerType.SPECIAL)
	player.add_exchange(22)
func modify_power_value(ctx:ResourceSystem.PowerValueContext):
	ctx.special_value = power_value

func validate_enterspace_addition_cost(player:PlayerState)->bool:
	if not ResourceSystem.validate_special_cost(player,Enums.SpecialCostType.DISCARD_POWER,1):
		return false
	if not ResourceSystem.validate_resource_spend(player,Enums.ResourceType.VP,7):
		return false
	return true
	#for area in Enums.PowerArea.values():
		#if area == Enums.PowerArea.POWER_GAIA:
			#continue
		#if player.powers[area][PlayerState.PowerType.SPECIAL] >0:
			#return true
	#return false

func execute_enterspace_addtion_cost(player:PlayerState)->bool:
	ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.DISCARD_POWER,1)
	ScoreSystem.apply_change_vp(player,-2,Enums.ScoringType.ENTER_SPACESHIP)
	return true
	#for area in Enums.PowerArea.values():
		#if area == Enums.PowerArea.POWER_GAIA:
			#continue
		#if player.powers[area][PlayerState.PowerType.SPECIAL] >0:
			#player.remove_power(area,1,PlayerState.PowerType.SPECIAL)
			#player.add_power(Enums.PowerArea.POWER_GAIA,1,PlayerState.PowerType.SPECIAL)
			#return true
	#return false

func override_burn_charge_power()->bool:
	return true

func apply_burn_charge_power(player:PlayerState,times:int):
	var brainstone_used = 0
	if player.powers[Enums.PowerArea.POWER2][PlayerState.PowerType.SPECIAL] >0:
		brainstone_used = 1
		player.remove_power(Enums.PowerArea.POWER2,1,PlayerState.PowerType.SPECIAL)
		player.remove_power(Enums.PowerArea.POWER2,1)
		player.add_power(Enums.PowerArea.POWER3,1,PlayerState.PowerType.SPECIAL)
	ResourceSystem.apply_special_cost(player,Enums.SpecialCostType.DISCARD_POWER2,2*(times- brainstone_used))
	ResourceSystem.apply_gain_resource(player,Enums.IncomeType.GAIN_POWER3,1*(times- brainstone_used),Enums.ScoringType.FACTION_ABILITY)
func override_power_spend(player:PlayerState,num:int)->bool:
	var powers = player.powers[Enums.PowerArea.POWER3]
	if powers[PlayerState.PowerType.NORMAL] >= num and powers[PlayerState.PowerType.SPECIAL] > 0:
		return true
	return false
