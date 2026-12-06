class_name FederationPowerWindow
extends Control
@onready var label: Label = $MarginContainer/Panel/MarginContainer/Label

func on_tile_select(federations:Array[Vector2i],game:GameState,player:PlayerState):
	var federation_power = FederationSystem.calculate_federation_power(player,game)
	var building_power:int = FederationSystem.calculate_federations_total_power(federations,player,game)
	label.text = "能量： "+str(building_power)+" / "+ str(federation_power)
	
func initalize(game:GameState,player:PlayerState):
	var federation_power = FederationSystem.calculate_federation_power(player,game)
	label.text = "能量： 0"+" / "+ str(federation_power)
