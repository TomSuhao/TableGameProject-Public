class_name GameConfig
extends Resource

@export var player_num:int
@export var sector_num:int
@export var deepspace_num:int
@export var spaceship_num:int
@export var interspace_num:int
@export var sectors:Array[SectorConfig]
@export var deepspaces:Array[DeepspaceConfig]
@export var spaceships:SpaceshipBoardConfig
@export var interspaces:Array[InterspaceConfig]
@export var public_actions:ActionBoardConfig
#@export var boosters
#@export var round_scoring
#@export var final_scoring
