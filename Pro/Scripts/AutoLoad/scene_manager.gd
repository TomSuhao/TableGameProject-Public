extends Node

enum SceneType{
	LOBBY,
	GAME,
	REPLAY
}

var cache_scene:Dictionary[SceneType,PackedScene]

func _ready() -> void:
	Events.scene_change_request.connect(_on_scene_change_request)

func warmup_resources():
	cache_scene[SceneType.LOBBY] = load("res://Pro/Scenes/lobby.tscn")
	cache_scene[SceneType.GAME] = load("res://Pro/Scenes/main_pro.tscn")
	cache_scene[SceneType.REPLAY] = load("res://Pro/Scenes/replay_scene.tscn")
func _on_scene_change_request(type:SceneType):
	get_tree().change_scene_to_packed(cache_scene[type])
		
