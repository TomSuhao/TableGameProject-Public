extends AbilityConfig

@export var building_type:Enums.BuildingType
@export var unlock:UnloackAbilityConfig

func apply_building_ability_unlock(player:PlayerState,game:GameState,type:Enums.BuildingType):
	if type ==  building_type:
		var source_ctx = PendingRequestFactory.create_source_context(player.player_id,Enums.PendingSourceType.BUILDING,building_type)
		EffectSystem.apply_immediate_effect(player,game,unlock,source_ctx)
