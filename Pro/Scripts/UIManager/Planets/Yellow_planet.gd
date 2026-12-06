class_name Yellow_planet
extends Planets


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _init():
	texture = load("res://Assets/planets/黄星.png")
	scale = Vector2(0.5,0.5)
	pass
func get_type()->Enums.PlanetType:
	return Enums.PlanetType.YELLOW
