extends AbilityConfig

@export var level_type:Enums.ResearchType

func on_unlock(player:PlayerState,game:GameState):
	var advance_ctx = BaseCommand.SourceContext.new()
	advance_ctx.source_type = Enums.PendingSourceType.FACTION
	ResearchSystem.apply_advance_level(player,game,level_type,advance_ctx)
