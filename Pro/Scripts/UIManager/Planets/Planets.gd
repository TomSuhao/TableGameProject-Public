class_name Planets
extends Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func get_type()->Enums.PlanetType:
	return Enums.PlanetType

static func new_planet(type : Enums.PlanetType)->Planets:
	var planet : Planets
	match type:
		Enums.PlanetType.BLUE:
			planet = Blue_planet.new()
		Enums.PlanetType.RED:
			planet = Red_planet.new()
		Enums.PlanetType.ORANGE:
			planet = Orange_planet.new()
		Enums.PlanetType.YELLOW:
			planet = Yellow_planet.new()
		Enums.PlanetType.BROWN:
			planet = Brown_planet.new()
		Enums.PlanetType.GREY:
			planet = Grey_planet.new()
		Enums.PlanetType.WHITE:
			planet = White_planet.new()
		Enums.PlanetType.PURPLE:
			planet = Purple_planet.new()
		Enums.PlanetType.GREEN:
			planet = Green_planet.new()
		Enums.PlanetType.CYAN:
			planet = Cyan_planet.new()
		Enums.PlanetType.PINK:
			planet = Pink_planet.new()
		Enums.PlanetType.BLACK:
			planet = Black_planet.new()
	return planet
