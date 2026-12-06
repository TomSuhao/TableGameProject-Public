class_name EffectSystem

static func apply_immediate_effect(player:PlayerState,game:GameState,effect:BaseEffectConfig,source_ctx:Dictionary):
	match  effect.effect_type:
		BaseEffectConfig.EffectType.RESOURCE_GAIN:
			effect = effect as ResourceGainConfig
			var source_type = source_ctx["source_type"]
			var score_source:Enums.ScoringType
			match source_type:
				Enums.PendingSourceType.ACTION:
					score_source = Enums.ScoringType.QIC_ACTION
				Enums.PendingSourceType.RESEARCH_LEVEL:
					score_source = Enums.ScoringType.TECH_LEVEL_GAIN
				Enums.PendingSourceType.TECH_TILE:
					score_source = Enums.ScoringType.STANDARD_TECH
				Enums.PendingSourceType.FEDERATION:
					var super_source = source_ctx["level"]
					match super_source:
						Enums.PendingSourceType.FEDERATION:
							score_source = Enums.ScoringType.FEDERATION
						Enums.PendingSourceType.ARTIFACT:
							score_source = Enums.ScoringType.ARTIFACT
						Enums.PendingSourceType.ACTION:
							score_source = Enums.ScoringType.QIC_ACTION
				Enums.PendingSourceType.BUILDING:
					score_source = Enums.ScoringType.FACTION_ABILITY
				Enums.PendingSourceType.ARTIFACT:
					score_source = Enums.ScoringType.ARTIFACT
			for income in effect.resource_gain:
				ResourceSystem.apply_gain_resource(player,income,effect.resource_gain[income],score_source)
		BaseEffectConfig.EffectType.UNLOCK_ABILITY:
			effect = effect as UnloackAbilityConfig
			player.add_ability(effect.unlock_ability.id)
			ConfigLoader.get_ability_config(effect.unlock_ability.id).on_unlock(player,game)
		BaseEffectConfig.EffectType.ACTION_GAIN:
			effect = effect as ActionGainConfig
			player.gain_action(effect.action_gain.action_type)
		BaseEffectConfig.EffectType.SPECIAL_AWARD:
			effect = effect as SpecialAwardConfig
			match effect.special_award:
				Enums.SpecialGainType.GAIAFORMER:
					player.unlock_gaiaformer()
				Enums.SpecialGainType.GAIN_TECH_TILE:
					game.push_request(player.player_id,PendingRequestFactory.creat_effect_pending_request(source_ctx,effect.effect_type,Enums.SpecialGainType.GAIN_TECH_TILE))
				Enums.SpecialGainType.GAIN_FEDERATION:
					var source_type = source_ctx["source_type"]
					var type = source_ctx["type"]
					var ctx = BaseCommand.SourceContext.new()
					ctx.source_type = source_type
					ctx.subtype = type
					if source_type == Enums.PendingSourceType.RESEARCH_LEVEL and type == Enums.ResearchType.TERRAFORMING:
						var federation = game._research_state.get_terra_federation()
						FederationSystem.apply_gain_federation(player,game,federation,ctx)
					elif source_type == Enums.PendingSourceType.BUILDING and type == Enums.BuildingType.PLANETARY_INSTITUE:
						var federation = player.get_faction().planetary_institue.federation_type
						FederationSystem.apply_gain_federation(player,game,federation,ctx)
					else:
						game.push_request(player.player_id,PendingRequestFactory.creat_effect_pending_request(source_ctx,effect.effect_type,Enums.SpecialGainType.GAIN_FEDERATION))
				Enums.SpecialGainType.SCORE_FEDERATION:
					game.push_request(player.player_id,PendingRequestFactory.creat_effect_pending_request(source_ctx,effect.effect_type,Enums.SpecialGainType.SCORE_FEDERATION))
		BaseEffectConfig.EffectType.SPECIAL_MINER:
			effect = effect as SpecialMinerConfig
			if effect.place_type != SpecialMinerConfig.MinerPlaceType.ON_BOARD:
				game.push_request(player.player_id,PendingRequestFactory.creat_effect_pending_request(source_ctx,effect.effect_type,-1))
			else:
				var type_count:int = source_ctx["level"]
				var trigger_array:Array[ScoreEffectConfig.ConditionType]
				trigger_array.append(ScoreEffectConfig.ConditionType.MINER)
				if effect.specific_planet_type == Enums.PlanetType.GREEN:
					trigger_array.append(ScoreEffectConfig.ConditionType.GREEN)
				if effect.specific_planet_type == Enums.PlanetType.PINK:
					trigger_array.append(ScoreEffectConfig.ConditionType.PINK)
				if MapSystem.calculate_player_type_count(player,game._board_state).size()>type_count:
					trigger_array.append(ScoreEffectConfig.ConditionType.NEW_TYPE)
				
				for trigger in trigger_array:
					ScoreSystem.apply_trigger_score(player,game._round_state,trigger)
					for ability in player.abilities:
						ConfigLoader.get_ability_config(ability).apply_trigger_award(player,trigger)
		BaseEffectConfig.EffectType.SCORE_EFFECT:
			effect = effect as ScoreEffectConfig
			var source_type = source_ctx["source_type"]
			var score_source:Enums.ScoringType
			match source_type:
				Enums.PendingSourceType.ACTION:
					score_source = Enums.ScoringType.QIC_ACTION
				Enums.PendingSourceType.RESEARCH_LEVEL:
					score_source = Enums.ScoringType.TECH_LEVEL_GAIN
				Enums.PendingSourceType.TECH_TILE:
					score_source = Enums.ScoringType.ADVANCED_TECH
				Enums.PendingSourceType.FEDERATION:
					score_source = Enums.ScoringType.FEDERATION
				Enums.PendingSourceType.BUILDING:
					score_source = Enums.ScoringType.FACTION_ABILITY
				Enums.PendingSourceType.ARTIFACT:
					score_source = Enums.ScoringType.ARTIFACT
			if effect.way == ScoreEffectConfig.GainType.IMMEDIATELY:
				var num = ScoreSystem.calculate_player_condition(player,game._board_state,effect.condition)
				ResourceSystem.apply_gain_resource(player,effect.resource_type,num*effect.count_value+effect.base_value,score_source)
		BaseEffectConfig.EffectType.ACTION_ENHANCE:
			effect = effect as ActionEnhanceConfig
			game.push_request(player.player_id,PendingRequestFactory.creat_effect_pending_request(source_ctx,effect.effect_type,effect.get_action_ehance()))
		BaseEffectConfig.EffectType.SPECIAL_ACTION:
			effect = effect as SpecialActionConfig
			game.push_request(player.player_id,PendingRequestFactory.create_special_action_pending_request(source_ctx,effect.special_action_type,))
