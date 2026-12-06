##单例模式，配置类加载器

extends Node
#============核心属性==================
var _building_configs : Dictionary[Enums.BuildingType,BuildingConfig] ##key： BuildingType value: BuildingConfig
var _planet_configs:Dictionary[Enums.PlanetType,PlanetConfig]
var _sector_configs:Dictionary[int,SectorConfig]
var _interspace_configs:Dictionary[int,InterspaceConfig]
var _deepspace_configs:Dictionary[int,DeepspaceConfig]
var _tech_tile_configs:Dictionary[Enums.TechTileType,TechTileConfig]
var _addition_tech_board_configs:Dictionary[Enums.AdditionTechBoardType,AdditionTechBoardConfig]
var _federation_configs:Dictionary[Enums.FederationType,FederationConfig]
var _research_board_configs:Dictionary[int,ResearchBoardConfig]
var _action_configs:Dictionary[Enums.ActionType,ActionConfig]
var _artifact_configs:Dictionary[Enums.ArtifactType,ArtifactConfig]
var _action_board_configs:Dictionary[int,ActionBoardConfig]
var _spaceship_board_configs:Dictionary[int,SpaceshipBoardConfig]
var _booster_configs:Dictionary[Enums.BoosterType,BoosterConfig]
var _round_scoring_configs:Dictionary[Enums.RoundScoringType,RoundScoringConfig]
var _final_scoring_configs:Dictionary[Enums.FinalScoringType,FinalScoringConfig]
var _faction_configs:Dictionary[Enums.FactionType,FactionConfig]
var _ability_configs:Dictionary[int,AbilityConfig]
var _exchange_configs:Dictionary[int,ExchangeConfig]
	
#============核心函数==============
func reload_configs():
	_load_generic_config("res://Pro/Scripts/Config/Buildings/",_building_configs,BuildingConfig,"building_type")
	_load_generic_config("res://Pro/Scripts/Config/Planets/",_planet_configs,PlanetConfig,"planet_type")
	_load_generic_config("res://Pro/Scripts/Config/MapBoard/Sectors/",_sector_configs,SectorConfig,"number")
	_load_generic_config("res://Pro/Scripts/Config/MapBoard/Interspace/",_interspace_configs,InterspaceConfig,"number")
	_load_generic_config("res://Pro/Scripts/Config/MapBoard/Deepspaces/",_deepspace_configs,DeepspaceConfig,"number")
	_load_generic_config("res://Pro/Scripts/Config/ResearchBoard/TechTile/",_tech_tile_configs,TechTileConfig,"tech_tile_type")
	_load_generic_config("res://Pro/Scripts/Config/ResearchBoard/AdditionTechBoard/",_addition_tech_board_configs,AdditionTechBoardConfig,"board_type")
	_load_generic_config("res://Pro/Scripts/Config/Federation/",_federation_configs,FederationConfig,"federation_type")
	_load_generic_config("res://Pro/Scripts/Config/ResearchBoard/",_research_board_configs,ResearchBoardConfig,"id")
	_load_generic_config("res://Pro/Scripts/Config/Action/",_action_configs,ActionConfig,"action_type")
	_load_generic_config("res://Pro/Scripts/Config/Artifact/",_artifact_configs,ArtifactConfig,"artifact_type")
	_load_generic_config("res://Pro/Scripts/Config/Action/",_action_board_configs,ActionBoardConfig,"id")
	_load_generic_config("res://Pro/Scripts/Config/Spaceship/",_spaceship_board_configs,SpaceshipBoardConfig,"id")
	_load_generic_config("res://Pro/Scripts/Config/Booster/",_booster_configs,BoosterConfig,"booster_type")
	_load_generic_config("res://Pro/Scripts/Config/Round/RoundScoring/",_round_scoring_configs,RoundScoringConfig,"round_type")
	_load_generic_config("res://Pro/Scripts/Config/Round/FinalScoring/",_final_scoring_configs,FinalScoringConfig,"final_type")
	_load_generic_config("res://Pro/Scripts/Config/PlayerBoard/Faction/",_faction_configs,FactionConfig,"faction_type")
	_load_generic_config("res://Pro/Scripts/Config/Ability/",_ability_configs,AbilityConfig,"id")
	_load_generic_config("res://Pro/Scripts/Config/Exchange/",_exchange_configs,ExchangeConfig,"id")
#-----------单独查询--------------
func get_building_config(type:Enums.BuildingType)->BuildingConfig:
	if type == Enums.BuildingType.ACADEMIES_RIGHT:
		return _building_configs.get(Enums.BuildingType.ACADEMIES_LEFT)
	return _building_configs.get(type)
func get_planet_config(type:Enums.PlanetType)->PlanetConfig:
	return _planet_configs.get(type)
func get_sector_config(num:int)->SectorConfig:
	return _sector_configs.get(num)
func get_interspace_config(num:int)->InterspaceConfig:
	return _interspace_configs.get(num)
func get_deepspace_config(num:int)->DeepspaceConfig:
	return _deepspace_configs.get(num)
func get_tech_tile_config(type:Enums.TechTileType)->TechTileConfig:
	return _tech_tile_configs.get(type)
func get_addition_tech_board_config(type:Enums.AdditionTechBoardType)->AdditionTechBoardConfig:
	return _addition_tech_board_configs.get(type)
func get_federation_config(type:Enums.FederationType)->FederationConfig:
	return _federation_configs.get(type)
func get_research_board_config(id:int)->ResearchBoardConfig:
	return _research_board_configs.get(id)
func get_action_config(type:Enums.ActionType)->ActionConfig:
	return _action_configs.get(type)
func get_artifact_config(type:Enums.ArtifactType)->ArtifactConfig:
	return _artifact_configs.get(type)
func get_action_board_config(id:int)->ActionBoardConfig:
	return _action_board_configs.get(id)
func get_spaceship_board_config(id:int)->SpaceshipBoardConfig:
	return _spaceship_board_configs.get(id)
func get_booster_config(type:Enums.BoosterType)->BoosterConfig:
	return _booster_configs.get(type)
func get_round_scoring_config(type:Enums.RoundScoringType)->RoundScoringConfig:
	return _round_scoring_configs.get(type)
func get_final_scoring_config(type:Enums.FinalScoringType)->FinalScoringConfig:
	return _final_scoring_configs.get(type)
func get_faction_config(type:Enums.FactionType)->FactionConfig:
	return _faction_configs.get(type)
func get_ability_config(id:int)->AbilityConfig:
	return _ability_configs.get(id)
func get_exchange_config(id:int)->ExchangeConfig:
	return _exchange_configs.get(id)
#--------------按照类别查询-----------------
func get_tech_tile_by_area_type(area_type:Enums.TechTileArea)->Array[Enums.TechTileType]:
	var array:Array[Enums.TechTileType]
	for type in _tech_tile_configs:
		if _tech_tile_configs[type].tech_tile_area == area_type:
			array.append(type)
	return array
func get_addition_tech_boards()->Array[Enums.AdditionTechBoardType]:
	var array:Array[Enums.AdditionTechBoardType]
	for type in _addition_tech_board_configs:
			array.append(type)
	return array
func get_federation_by_area_type(area_type:Enums.FederationArea)->Array[Enums.FederationType]:
	var array:Array[Enums.FederationType]
	for type in _federation_configs:
		if _federation_configs[type].federation_area == area_type:
			array.append(type)
	return array
func get_action_by_area_type(area_type:Enums.ActionArea)->Array[Enums.ActionType]:
	var array:Array[Enums.ActionType]
	for type in _action_configs:
		if _action_configs[type]._action_configs == area_type:
			array.append(type)
	return array
func get_artifacts()->Array[Enums.ArtifactType]:
	var array:Array[Enums.ArtifactType]
	for type in _artifact_configs:
			array.append(type)
	return array
func get_boosters()->Array[Enums.BoosterType]:
	var array:Array[Enums.BoosterType]
	for type in _booster_configs:
		array.append(type)
	return array
func get_round_scorings()->Array[Enums.RoundScoringType]:
	var array:Array[Enums.RoundScoringType]
	for type in _round_scoring_configs:
		array.append(type)
	return array
func get_final_scorings()->Array[Enums.FinalScoringType]:
	var array:Array[Enums.FinalScoringType]
	for type in _final_scoring_configs:
		array.append(type)
	return array
func get_factions()->Array[Enums.FactionType]:
	var array:Array[Enums.FactionType]
	for type in _faction_configs:
		if type != Enums.FactionType.NONE:
			array.append(type)
	return array
#==============内部函数================
#-----------------加载resource--------------
func _load_generic_config(target_path:String,target_dict:Dictionary,expect_class:Script,key_field:String):
	var dir = DirAccess.open(target_path)
	if not dir:
		return 
	for file in dir.get_files():
		var clean_name = file.trim_suffix(".remap")
		if clean_name.ends_with(".tres"):
			var res_path = target_path.path_join(clean_name)
			var res = load(res_path)
	
			if is_instance_of(res,expect_class):
				var config_key = res.get(key_field)
				if config_key != null and str(config_key) != "":
					target_dict[config_key] = res
	for dir_name in dir.get_directories():
		var sub_dir_path = target_path.path_join(dir_name)
		_load_generic_config(sub_dir_path,target_dict,expect_class,key_field)
			
			
			
