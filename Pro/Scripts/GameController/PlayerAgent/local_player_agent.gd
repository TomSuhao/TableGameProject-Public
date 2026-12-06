##本地玩家代理，玩家的操作都记录在指令数组里，玩家的本地预操作全部在本地gamestate副本里
##玩家所有本地操作不经过GameController，知道玩家提交回合。玩家将pendingCommand里的指令依次发送给GameController
##玩家按下撤回按钮则清空所有指令和gs副本，重新拷贝一个gamestate再在此上操作
class_name LocalPlayerAgent
extends PlayerAgent

signal command_submitted(cmd:BaseCommand)##内部指令预演
signal local_command_execute(cmd:BaseCommand)
signal player_confirm()
signal update_ui_prompt(prompt:String,type:TopUI.BannerType)
signal update_action_available(action_dict:Dictionary[String,bool])
signal update_resource_change(resource_dict:Dictionary[Enums.ResourceType,int])

#---------核心属性=========
var _pending_commands:Array[BaseCommand]##用于记录本地的指令数组，撤销的时候清空
var _local_state_snapshots:Array[GameState]##用于记录本地的gamestate，撤销的时候清空
#============虚函数=============
func _ready():
	super._ready()
	command_submitted.connect(_on_agent_command_recieved)
#===========核心函数==========
##对于游戏更新指令的处理
func _on_game_state_updated(game:GameState,source:String):
	gamestate = game
	if source == "localplayerstate":
		on_prompt_update(game)
		on_available_action_update(game)
		return
	##如果是GameController发过来的权威状态
	elif source == "gamecontroller":
		if not game.get_player_pending_requests(player_id).is_empty():
			#if  _rebase_local_state(game):
				#return
			#else :
				_clear_local_state()
		else:
			_clear_local_state()
	elif source == "full_sync":
		_clear_local_state()
	super._on_game_state_updated(game,source)
	on_prompt_update(game)
	on_available_action_update(game)
##变基成最新戏状态
func _rebase_local_state(game:GameState)->bool:
	var temp_snapshots:Array[GameState]
	var current_sim_state = game.duplicate(true)
	temp_snapshots.append(current_sim_state.duplicate(true))
	
	for cmd in _pending_commands:
		if cmd.validate(current_sim_state):
			cmd.execute(current_sim_state)
			temp_snapshots.append(current_sim_state.duplicate(true))
		else:
			return false
	
	_local_state_snapshots = temp_snapshots
	Events.game_state_updated.emit(current_sim_state,"localplayerstate")
	return true
##清空本地游戏状态
func _clear_local_state():
	_pending_commands.clear()
	_local_state_snapshots.clear()
	is_my_turn_active = false
func _start_turn():
	if _local_state_snapshots.is_empty():
		_local_state_snapshots.append(gamestate.duplicate(true))
	else:
		print("快照复制失败，未清理之前快照")
func _end_turn():
	_clear_local_state()
	player_confirm.emit()
func _on_request_solve(type:BaseRequestWindow.RequestPanelType,decision:Dictionary):
	if SessionData.player_id != player_id:
		return
	if gamestate.get_player_pending_requests(player_id).is_empty():
		return
	match type:
		BaseRequestWindow.RequestPanelType.PASSIVE_CHARGE:
			var request = gamestate.peek_request(player_id)
			var cmd = PassiveChargeCommand.new(player_id,request["request_id"])
			var power = request["value"]
			var player = gamestate.get_player(player_id)
			power = mini(power,ResourceSystem.calculate_power_charge_capacity(player))
			power = mini(power,player.get_resource_count(Enums.ResourceType.VP)+1)
			cmd.accept= decision["accept"]
			cmd.num = power
			if not cmd.validate(gamestate):
				Events.game_state_updated.emit(gamestate,"localplayerstate")
			else:
				_end_turn()
				confirm_command.emit.call_deferred(cmd)
		BaseRequestWindow.RequestPanelType.POWER_INCOME:
			var request = gamestate.peek_request(player_id)
			var cmd = PowerIncomeCommand.new(player_id,request["request_id"])
			var array = decision["order"]
			cmd.order = array
			if not cmd.validate(gamestate):
				Events.game_state_updated.emit(gamestate,"localplayerstate")
			else:
				_end_turn()
				confirm_command.emit.call_deferred(cmd)
		BaseRequestWindow.RequestPanelType.GAIA_TECH_TILE:
			var request = gamestate.peek_request(player_id)
			var cmd = SpecialActionCommand.new(player_id,request["request_id"])
			cmd.request = request
			cmd.params["value"] = decision["num"]
			if not cmd.validate(gamestate):
				Events.game_state_updated.emit(gamestate,"localplayerstate")
			else:
				command_submitted.emit.call_deferred(cmd)
		BaseRequestWindow.RequestPanelType.GAIA_RESOURCE:
			var request = gamestate.peek_request(player_id)
			var cmd = SpecialActionCommand.new(player_id,request["request_id"])
			cmd.request = request
			cmd.params["value"] = decision["exchange"]
			if not cmd.validate(gamestate):
				Events.game_state_updated.emit(gamestate,"localplayerstate")
			else:
				_end_turn()
				confirm_command.emit.call_deferred(cmd)
		BaseRequestWindow.RequestPanelType.CHOOSE_ACTION:
			var request = gamestate.peek_request(player_id)
			var cmd = SpecialActionCommand.new(player_id,request["request_id"])
			cmd.request = request
			cmd.params["value"] = decision["type"]
			if not cmd.validate(gamestate):
				Events.game_state_updated.emit(gamestate,"localplayerstate")
			else:
				_end_turn()
				confirm_command.emit.call_deferred(cmd)
		BaseRequestWindow.RequestPanelType.SPECIAL_PASSIVE_CHARGE:
			var request = gamestate.peek_request(player_id)
			var cmd = SpecialActionCommand.new(player_id,request["request_id"])
			cmd.request = request
			cmd.params["accept"] = decision["accept"]
			cmd.params["value"] = decision["order"]
			if not cmd.validate(gamestate):
				Events.game_state_updated.emit(gamestate,"localplayerstate")
			else:
				_end_turn()
				confirm_command.emit.call_deferred(cmd)
		BaseRequestWindow.RequestPanelType.SPECIAL_POWER_SPEND:
			var request = gamestate.peek_request(player_id)
			var cmd = SpecialActionCommand.new(player_id,request["request_id"])
			cmd.request = request
			cmd.params["type"] = request["param"]["type"]
			cmd.params["value"] = decision["first"]
			cmd.params["id"] = request["param"]["id"]
			cmd.params["times"] = request["param"]["times"]
			if not cmd.validate(gamestate):
				Events.game_state_updated.emit(gamestate,"localplayerstate")
			else:
				command_submitted.emit.call_deferred(cmd)
				
func _on_user_input(action_type:UIManager.ActionType,ctx:UIManager.UserActionContext):
	if SessionData.player_id != player_id:
		return
	if gamestate.get_player_pending_requests(player_id).is_empty() or action_type == UIManager.ActionType.CLICK_TILE or action_type == UIManager.ActionType.UNDO:
		_handel_normal_request(action_type,ctx)
	else:
		_handle_pending_request(action_type,ctx)
func _handel_normal_request(action_type:UIManager.ActionType,ctx:UIManager.UserActionContext):
	match action_type:
		UIManager.ActionType.CLICK_TILE:
			target_coords = ctx.coords
			on_available_action_update(gamestate)
			print(target_coords)
		UIManager.ActionType.BUILD:
			var cmd = BuildCommand.new(player_id)
			cmd.map_coords = target_coords
			cmd.building_type = ctx.type
			command_submitted.emit(cmd)
		UIManager.ActionType.ADVANCE:
			var cmd = AdvanceCommand.new(player_id)
			cmd.research_type = ctx.type
			command_submitted.emit(cmd)
		UIManager.ActionType.ROTATE:
			var cmd = RotateCommand.new(player_id)
			cmd.coords = target_coords
			confirm_command.emit(cmd)
		UIManager.ActionType.CONFIRM_MAP:
			var cmd = ConfirmMapCommand.new(player_id)
			if cmd.validate(gamestate):
				_end_turn()
				confirm_command.emit(cmd)
		UIManager.ActionType.SPACESHIP:
			var cmd = EnterSpaceshipCommand.new(player_id)
			cmd.coords = target_coords
			command_submitted.emit(cmd)
		UIManager.ActionType.ACTION:
			var cmd = ActionCommand.new(player_id)
			cmd.action_type = ctx.type
			command_submitted.emit(cmd)
		UIManager.ActionType.ARTIFACT:
			var cmd = ArtifactCommand.new(player_id)
			cmd.artifact_type = ctx.type
			command_submitted.emit(cmd)
		UIManager.ActionType.FEDERATION:
			var cmd = FederationCommand.new(player_id)
			cmd.federations = ctx.array
			command_submitted.emit(cmd)
		UIManager.ActionType.CONFIRM:
			_confirm_turn()
		UIManager.ActionType.UNDO:
			_undo_local_action()
		UIManager.ActionType.PASS:
			var cmd = PassCommand.new(player_id)
			command_submitted.emit(cmd)
		UIManager.ActionType.PLACE_BUILDING:
			var cmd = PlaceBuildingCommand.new(player_id)
			cmd.coords = target_coords
			command_submitted.emit(cmd)
		UIManager.ActionType.CHOOSE_FACTION:
			var cmd = FactionCommand.new(player_id)
			cmd.faction_type = ctx.type
			command_submitted.emit(cmd)
		UIManager.ActionType.CHOOSE_BOOSTER:
			var cmd = BoosterCommand.new(player_id)
			cmd.booster_type = ctx.type
			command_submitted.emit(cmd)
		UIManager.ActionType.EXCHANGE:
			var cmd = ExchangeCommand.new(player_id)
			cmd.exchange_id = ctx.type
			cmd.times = ctx.value
			command_submitted.emit(cmd)
##处理子行动，首先解析行动字典，然后根绝行动字典是否匹配玩家行动，正确则执行，错误不执行
func _handle_pending_request(action_type:UIManager.ActionType,ctx:UIManager.UserActionContext):
	var pending_ctx = gamestate.peek_request(player_id)
	var pending_request_type = pending_ctx["request_type"]
	var source_type = pending_ctx["source"]["source_type"]
	var type = pending_ctx["source"]["type"]
	var level = pending_ctx["source"]["level"]
	var special_first = pending_ctx["source"]["first"]
	var request_id = pending_ctx["request_id"]
	match pending_request_type:
		PendingRequestFactory.PendingRequestType.EFFECT:
			var effect_type = pending_ctx["effect_type"]
			var effect_subtype = pending_ctx["effect_subtype"]
			match effect_type:
				BaseEffectConfig.EffectType.ACTION_ENHANCE:
					match effect_subtype:
						ActionEnhanceConfig.ActionEnhanceType.TERRA:
							if action_type == UIManager.ActionType.BUILD and ctx.type == Enums.BuildingType.MINER:
								var cmd = BuildCommand.new(player_id,request_id)
								cmd.map_coords = target_coords
								cmd.building_type = ctx.type
								if source_type == Enums.PendingSourceType.ACTION:
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									cmd.action_context.first = special_first
									command_submitted.emit(cmd)
						ActionEnhanceConfig.ActionEnhanceType.RANGE:
							if (action_type == UIManager.ActionType.BUILD and 
								(ctx.type == Enums.BuildingType.MINER or ctx.type == Enums.BuildingType.GAIAFORMER)
								):
								var cmd = BuildCommand.new(player_id,request_id)
								cmd.map_coords = target_coords
								cmd.building_type = ctx.type
								if source_type == Enums.PendingSourceType.ACTION:
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									command_submitted.emit(cmd)
							elif action_type == UIManager.ActionType.SPACESHIP:
								var cmd = EnterSpaceshipCommand.new(player_id,request_id)
								cmd.coords  = target_coords
								if source_type == Enums.PendingSourceType.ACTION:
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									command_submitted.emit(cmd)
						ActionEnhanceConfig.ActionEnhanceType.FAST_GAIA:
							if action_type == UIManager.ActionType.BUILD and ctx.type == Enums.BuildingType.GAIAFORMER:
								var cmd = BuildCommand.new(player_id,request_id)
								cmd.map_coords = target_coords
								cmd.building_type = ctx.type
								if source_type == Enums.PendingSourceType.ACTION:
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									cmd.action_context.first = special_first
									command_submitted.emit(cmd)
						ActionEnhanceConfig.ActionEnhanceType.ADVANCE:
							if action_type == UIManager.ActionType.ADVANCE:
								var cmd = AdvanceCommand.new(player_id,request_id)
								cmd.research_type = ctx.type
								if source_type == Enums.PendingSourceType.ACTION:
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									cmd.action_context.first = special_first
									command_submitted.emit(cmd)
								elif source_type == Enums.PendingSourceType.TECH_TILE:
									cmd.action_context.source_type = source_type
									command_submitted.emit(cmd)
								elif source_type == Enums.PendingSourceType.FACTION:
									cmd.action_context.source_type = source_type
									command_submitted.emit(cmd)
								
						ActionEnhanceConfig.ActionEnhanceType.UPGRADE:
							if action_type == UIManager.ActionType.BUILD :
								var cmd = BuildCommand.new(player_id,request_id)
								cmd.map_coords = target_coords
								cmd.building_type = ctx.type
								if source_type == Enums.PendingSourceType.ACTION and ConfigLoader.get_action_config(type).get_target_building() == ctx.type:
									cmd.action_context.source_type = source_type
									cmd.action_context.subtype = type
									cmd.action_context.first = special_first
									command_submitted.emit(cmd)
				BaseEffectConfig.EffectType.SPECIAL_AWARD:
					if effect_subtype == Enums.SpecialGainType.GAIN_TECH_TILE:
						if action_type == UIManager.ActionType.TECH_TILE:
							var cmd = GainTechTileCommand.new(player_id,request_id)
							cmd.tech_tile_type = ctx.type
							cmd.action_context.source_type = source_type
							cmd.action_context.subtype = type
							command_submitted.emit(cmd)
					elif effect_subtype == Enums.SpecialGainType.SCORE_FEDERATION:
						if action_type == UIManager.ActionType.CHOOSE_FEDERATION:
							var cmd = ScoreFederationCommand.new(player_id,request_id)
							cmd.federation_type = ctx.type
							cmd.action_context.source_type = source_type
							cmd.action_context.subtype = type
							command_submitted.emit(cmd)
					elif effect_subtype == Enums.SpecialGainType.GAIN_FEDERATION:
						if action_type ==UIManager.ActionType.CHOOSE_FEDERATION:
							var cmd = GainFederationCommand.new(player_id,request_id)
							cmd.federation_type = ctx.type
							cmd.action_context.source_type = source_type
							command_submitted.emit(cmd)
				BaseEffectConfig.EffectType.SPECIAL_MINER:
					#还要验证矿场类型是否一致
					if action_type == UIManager.ActionType.BUILD:
						var cmd = BuildCommand.new(player_id,request_id)
						cmd.map_coords = target_coords
						cmd.building_type = ctx.type
						match source_type:
							Enums.PendingSourceType.ACTION:
								cmd.action_context.source_type = source_type
								cmd.action_context.subtype = type
								cmd.action_context.first = special_first
							Enums.PendingSourceType.TECH_TILE:
								cmd.action_context.source_type = source_type
								cmd.action_context.subtype = type
							Enums.PendingSourceType.RESEARCH_LEVEL:
								cmd.action_context.source_type = source_type
								cmd.action_context.subtype = type
								cmd.action_context.value = level
							Enums.PendingSourceType.FEDERATION:
								cmd.action_context.source_type = source_type
								cmd.action_context.subtype = type
						command_submitted.emit(cmd)
		PendingRequestFactory.PendingRequestType.COVER_TECH_TILE:
			if action_type == UIManager.ActionType.TECH_TILE:
				var cmd = CoverTechTileCommand.new(player_id,request_id)
				cmd.tech_tile_type = ctx.type
				command_submitted.emit(cmd)
		PendingRequestFactory.PendingRequestType.CHOOSE_BOOSTER:
			if action_type == UIManager.ActionType.CHOOSE_BOOSTER:
				var cmd = BoosterCommand.new(player_id,request_id)
				cmd.booster_type = ctx.type
				command_submitted.emit(cmd)
		PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
			match pending_ctx["special_action_type"]:
				Enums.SpecialActionType.PLACE_STATION:
					if action_type == UIManager.ActionType.SPECIAL_ACTION:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = pending_ctx
						cmd.params["coords"] = target_coords
						command_submitted.emit(cmd)
				Enums.SpecialActionType.SWAP_PLANETARY_INSTITUE:
					if action_type == UIManager.ActionType.SPECIAL_ACTION:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = pending_ctx
						cmd.params["coords"] = target_coords
						command_submitted.emit(cmd)
				Enums.SpecialActionType.DOWNGRADE:
					if action_type == UIManager.ActionType.SPECIAL_ACTION:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = pending_ctx
						cmd.params["coords"] = target_coords
						command_submitted.emit(cmd)
				Enums.SpecialActionType.ADVANCE_LOWEST_LEVEL:
					if action_type == UIManager.ActionType.ADVANCE:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = pending_ctx
						cmd.params["type"] = ctx.type
						command_submitted.emit(cmd)
				Enums.SpecialActionType.PLACE_POWER_RING:
					if action_type == UIManager.ActionType.SPECIAL_ACTION:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = pending_ctx
						cmd.params["coords"] = target_coords
						command_submitted.emit(cmd)
				Enums.SpecialActionType.PINK_GAIA:
					if action_type == UIManager.ActionType.SPECIAL_ACTION:
						var cmd = SpecialActionCommand.new(player_id,request_id)
						cmd.request = pending_ctx
						cmd.params["coords"] = target_coords
						command_submitted.emit(cmd)
##在本地Gamestate快照中预演
func _on_agent_command_recieved(cmd:BaseCommand):
	var current_state = _local_state_snapshots.back()
	if not current_state:
		return
	if cmd.validate(current_state):
		var next_state = current_state.duplicate(true)
		cmd.execute(next_state)
		local_command_execute.emit(cmd)
		_pending_commands.append(cmd)
		_local_state_snapshots.append(next_state)
		on_resource_change_update(_local_state_snapshots.front(),next_state)
		Events.game_state_updated.emit(next_state,"localplayerstate")
##撤销Command指令，销毁一个Gamestate快照
func _undo_local_action():
	if _pending_commands.size()>0:
		_pending_commands.pop_back()
		_local_state_snapshots.pop_back()
		var previous_state = _local_state_snapshots.back()
		on_resource_change_update(_local_state_snapshots.front(),previous_state)
		Events.game_state_updated.emit(previous_state,"localplayerstate")
##提交回合，向GameController发送Command包
func _confirm_turn():
	#判断主行动
	var current_state = _local_state_snapshots.back()
	if not current_state:
		return
	if current_state._round_state.is_use_main_action and current_state.get_player_pending_requests(player_id).is_empty():
		var batch_command = BatchCommand.new(_pending_commands.duplicate(true),player_id)
		#锁定ui
		_end_turn()
		confirm_command.emit(batch_command)

##生成玩家提示
func on_prompt_update(game:GameState):
	if SessionData.player_id != player_id:
		return
	var prompt:String
	var type:TopUI.BannerType = TopUI.BannerType.SELF
	var is_me = game.get_current_player_id() == player_id or not game.get_player_pending_requests(player_id).is_empty() 
	if game.current_game_phase == GameState.GamePhaseType.GAME_END:
		prompt = "游戏结束"
		type = TopUI.BannerType.SELF
	elif not is_me:
		if _pending_commands.size()>0:
			prompt = "请确认回合"
			type = TopUI.BannerType.SELF
		else:
			prompt = "等待其他玩家行动"
			type = TopUI.BannerType.OTHER
	elif game.get_player_pending_requests(player_id).is_empty():
		match game.current_game_phase:
			GameState.GamePhaseType.ROTATE_SECTOR:
				prompt = "你的回合，旋转地图"
				if game._round_state.is_use_main_action:
					prompt = "请确认回合"
			GameState.GamePhaseType.CHOOSE_FACTION:
				prompt = "你的回合，选择种族"
				if game._round_state.is_use_main_action:
					prompt = "请确认回合"
			GameState.GamePhaseType.PLACE_BUILDING:
				prompt = "你的回合，放置初始建筑"
				if game._round_state.is_use_main_action:
					prompt = "请确认回合"
			GameState.GamePhaseType.CHOOSE_BOOSTER:
				prompt = "你的回合，选择助推板"
				if game._round_state.is_use_main_action:
					prompt = "请确认回合"
			_:
				if game._round_state.is_use_main_action:
					prompt = "快速行动或者确认回合"
				else:
					prompt = "你的回合，执行行动或者快速行动"
		type = TopUI.BannerType.SELF
	else:
		prompt = "请"+ _translate_request(game.peek_request(player_id))
		type = TopUI.BannerType.SELF
		
		if game.peek_request(player_id)["request_type"] == PendingRequestFactory.PendingRequestType.CHOOSE_BOOSTER:
			for action in game.get_player(player_id).actions.values():
				if action:
					prompt = "还有未使用个人行动"
					type = TopUI.BannerType.WARNING
	update_ui_prompt.emit(prompt,type)
func _translate_request(req:Dictionary)->String:
	var request:String
	var pending_request_type = req["request_type"]
	var source_type = req["source"]["source_type"]
	var type = req["source"]["type"]
	match pending_request_type:
		PendingRequestFactory.PendingRequestType.EFFECT:
			var effect_type = req["effect_type"]
			var effect_subtype = req["effect_subtype"]
			match effect_type:
				BaseEffectConfig.EffectType.ACTION_ENHANCE:
					match effect_subtype:
						ActionEnhanceConfig.ActionEnhanceType.TERRA:
							request = "选择一个星球建造矿场"
						ActionEnhanceConfig.ActionEnhanceType.RANGE:
							request = "选择一个星球建造矿场,放置盖亚机，或者进入舰队"
						ActionEnhanceConfig.ActionEnhanceType.FAST_GAIA:
							request = "选择一个星球放置盖亚机"
						ActionEnhanceConfig.ActionEnhanceType.ADVANCE:
							request = "选择一个科技升级"				
						ActionEnhanceConfig.ActionEnhanceType.UPGRADE:
							var building_type = ConfigLoader.get_action_config(type).get_target_building()
							if building_type == Enums.BuildingType.TRADING_CENTER:
								request = "选择一个建筑升级交易中心"
							elif building_type == Enums.BuildingType.RESEARCH_LAB:
								request = "选择一个建筑升级实验室"
				BaseEffectConfig.EffectType.SPECIAL_AWARD:
					if effect_subtype == Enums.SpecialGainType.GAIN_TECH_TILE:
						request = "选择获得一个科技板"
					elif effect_subtype == Enums.SpecialGainType.SCORE_FEDERATION:
						request = "选择一个自己的联邦标记"
					elif effect_subtype == Enums.SpecialGainType.GAIN_FEDERATION:
						request = "选择获得一个联邦标记"
				BaseEffectConfig.EffectType.SPECIAL_MINER:
					if source_type == Enums.PendingSourceType.RESEARCH_LEVEL:
						request = "选择太空放置一个失落星球"
					else:
						request = "选择新球放置一个矿场"
		PendingRequestFactory.PendingRequestType.COVER_TECH_TILE:
			request = "选择覆盖一个标准技板"
		PendingRequestFactory.PendingRequestType.CHOOSE_BOOSTER:
			request = "选择一个助推板"
		PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
			match req["special_action_type"]:
				Enums.SpecialActionType.PLACE_STATION:
					request = "选择一个太空放置空间站"
				Enums.SpecialActionType.SWAP_PLANETARY_INSTITUE:
					request = "选择一个矿场与要塞交换位置"
				Enums.SpecialActionType.DOWNGRADE:
					request = "选择一个实验室降级交易中心"
				Enums.SpecialActionType.ADVANCE_LOWEST_LEVEL:
					request = "选一个最低等级科技升级"
				Enums.SpecialActionType.PLACE_POWER_RING:
					request = "选择一个建筑放置能量环"
				Enums.SpecialActionType.PINK_GAIA:
					request = "选择一个粉星放置矿场"
		PendingRequestFactory.PendingRequestType.PASSIVE_CHARGE:
			request = "选择是否吸魔"
		PendingRequestFactory.PendingRequestType.POWER_INCOME:
			request = "选择魔力收入顺序"
		PendingRequestFactory.PendingRequestType.FACTION_ABILITY:
			match req["ability_id"]:
				45:#利爪要塞吸魔
					request = "选择特殊吸魔方式"
				47:#伊塔爆豆拿板
					request = "选择拿取科技板数量"
				48:#人类盖亚获得资源
					request = "选择交换的资源"
				49:#智械选择行动
					request = "选择一个要塞行动"
				20:#利爪使用脑石选择
					request = "选择是否使用脑石"
	return request

##显示可用按钮
func on_available_action_update(game:GameState):
	var action_dict:Dictionary[String,bool]##后面状态表示是否可用，true为可用，false为显示但不可用
	match gamestate.current_game_phase:
		GameState.GamePhaseType.LOBBY:
			pass
		GameState.GamePhaseType.ROTATE_SECTOR:
			action_dict["rotate"] = false
			action_dict["confirm_map"] = false
			#旋转地图验证
			var rotate_cmd = RotateCommand.new(player_id,)
			rotate_cmd.coords = target_coords
			if rotate_cmd.validate(game):
				action_dict["rotate"] = true
			#确认地图验证
			var confirm_map_cmd = ConfirmMapCommand.new(player_id,)
			if confirm_map_cmd.validate(game):
				action_dict["confirm_map"] = true
		GameState.GamePhaseType.CHOOSE_FACTION:
			pass
		GameState.GamePhaseType.PLACE_BUILDING:
			action_dict["place"] = false
			#放置建筑验证
			var place_cmd = PlaceBuildingCommand.new(player_id,)
			place_cmd.coords = target_coords
			if place_cmd.validate(game):
				action_dict["place"] = true
		GameState.GamePhaseType.CHOOSE_BOOSTER:
			pass
		GameState.GamePhaseType.GAME_END:
			pass
		GameState.GamePhaseType.GAME_ROUND:
			##通过Command指令验证
			var request_id = -1
			var pending_ctx = gamestate.peek_request(player_id)
			var pending_request_type = pending_ctx.get("request_type")
			var source_type = Enums.PendingSourceType.NONE
			var type = -1
			var value = 0
			if not pending_request_type == null:
				source_type = pending_ctx["source"]["source_type"]
				value = pending_ctx["source"]["level"]
				type = pending_ctx["source"]["type"]
				request_id = pending_ctx["request_id"]
			
			if gamestate.get_player_pending_requests(player_id).is_empty():
				action_dict["build_m"] = false
				action_dict["build_tc"] = false
				action_dict["build_sh"] = false
				action_dict["build_rl"] = false
				action_dict["build_ac1"] = false
				action_dict["build_ac2"] = false
				action_dict["enter_ship"] = false
				action_dict["gaia"] = false
				action_dict["pass"] = false
			else:
				match pending_request_type:
					PendingRequestFactory.PendingRequestType.EFFECT:
						var effect_type = pending_ctx["effect_type"]
						var effect_subtype = pending_ctx["effect_subtype"]
						match effect_type:
							BaseEffectConfig.EffectType.ACTION_ENHANCE:
								match effect_subtype:
									ActionEnhanceConfig.ActionEnhanceType.TERRA:
										action_dict["build_m"] = false
									ActionEnhanceConfig.ActionEnhanceType.RANGE:
										action_dict["build_m"] = false
										action_dict["gaia"] = false
										action_dict["enter_ship"] = false
									ActionEnhanceConfig.ActionEnhanceType.FAST_GAIA:
										action_dict["gaia"] = false		
									ActionEnhanceConfig.ActionEnhanceType.UPGRADE:
										var building_type = ConfigLoader.get_action_config(type).get_target_building()
										if building_type == Enums.BuildingType.TRADING_CENTER:
											action_dict["build_tc"] = false
										elif building_type == Enums.BuildingType.RESEARCH_LAB:
											action_dict["build_rl"] = false
							BaseEffectConfig.EffectType.SPECIAL_MINER:
								if source_type == Enums.PendingSourceType.RESEARCH_LEVEL:
									action_dict["build_lm"] = false
								else:
									action_dict["build_m"] = false
					PendingRequestFactory.PendingRequestType.SPECIAL_ACTION:
						match pending_ctx["special_action_type"]:
							Enums.SpecialActionType.PLACE_STATION:
								action_dict["special"] = false
							Enums.SpecialActionType.SWAP_PLANETARY_INSTITUE:
								action_dict["special"] = false
							Enums.SpecialActionType.DOWNGRADE:
								action_dict["special"] = false
							Enums.SpecialActionType.PLACE_POWER_RING:
								action_dict["special"] = false
							Enums.SpecialActionType.PINK_GAIA:
								action_dict["special"] = false
				
			#建造验证
			var build_cmd = BuildCommand.new(player_id,request_id)
			build_cmd.map_coords = target_coords
			build_cmd.action_context.source_type = source_type
			build_cmd.action_context.subtype = type
			build_cmd.action_context.value = value
			build_cmd.building_type = Enums.BuildingType.MINER
			if  build_cmd.validate(game): 
				action_dict["build_m"] = true
			build_cmd.building_type = Enums.BuildingType.TRADING_CENTER
			if  build_cmd.validate(game): 
				action_dict["build_tc"] = true
			build_cmd.building_type = Enums.BuildingType.PLANETARY_INSTITUE
			if build_cmd.validate(game): 
				action_dict["build_sh"] = true
			build_cmd.building_type = Enums.BuildingType.RESEARCH_LAB
			if  build_cmd.validate(game): 
				action_dict["build_rl"] = true
			build_cmd.building_type = Enums.BuildingType.ACADEMIES_LEFT
			if  build_cmd.validate(game): 
				action_dict["build_ac1"] = true
			build_cmd.building_type = Enums.BuildingType.ACADEMIES_RIGHT
			if  build_cmd.validate(game): 
				action_dict["build_ac2"] = true
			build_cmd.building_type = Enums.BuildingType.GAIAFORMER
			if  build_cmd.validate(game): 
				action_dict["gaia"] = true
			build_cmd.building_type = Enums.BuildingType.LOSTMINER
			if build_cmd.validate(game):
				action_dict["build_lm"] = true
			#进入舰队验证
			var enter_ship_cmd = EnterSpaceshipCommand.new(player_id,request_id)
			enter_ship_cmd.coords = target_coords
			enter_ship_cmd.action_context.source_type = source_type
			enter_ship_cmd.action_context.subtype = type
			enter_ship_cmd.action_context.value = value
			if  enter_ship_cmd.validate(game):
				action_dict["enter_ship"] = true
			#过回合验证
			var pass_cmd = PassCommand.new(player_id,request_id)
			if  pass_cmd.validate(game):
				action_dict["pass"] = true
			
			##特殊行动验证
			var special_cmd = SpecialActionCommand.new(player_id,request_id)
			special_cmd.request = pending_ctx
			special_cmd.params["coords"] = target_coords
			if special_cmd.validate(game):
				action_dict["special"] = true
	
	update_action_available.emit(action_dict)

func on_resource_change_update(game_start:GameState,game_now:GameState):
	if game_start == null:
		return
	if game_now.current_game_phase != GameState.GamePhaseType.GAME_ROUND:
		return
	var start_player = game_start.get_player(player_id)
	var now_player = game_now.get_player(player_id)
	
	var resource_change:Dictionary[Enums.ResourceType,int]
	for resource in start_player.resources:
		resource_change[resource] = now_player.get_resource_count(resource) - start_player.get_resource_count(resource) 
	update_resource_change.emit(resource_change)
