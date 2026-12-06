class_name Orange_planet
extends Planets


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _init():
	texture = load("res://Assets/planets/橙星.png")
	scale = Vector2(0.28,0.28)
	rotation = PI/36
	pass
func get_type()->Enums.PlanetType:
	return Enums.PlanetType.ORANGE
