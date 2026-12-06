class_name ResourceChangeWindow
extends Control

@onready var c: Label = $MarginContainer/Panel/MarginContainer/HBoxContainer/VBoxContainer/C
@onready var o: Label = $MarginContainer/Panel/MarginContainer/HBoxContainer/VBoxContainer2/O
@onready var k: Label = $MarginContainer/Panel/MarginContainer/HBoxContainer/VBoxContainer3/K
@onready var q: Label = $MarginContainer/Panel/MarginContainer/HBoxContainer/VBoxContainer4/Q
@onready var vp: Label = $MarginContainer/Panel/MarginContainer/HBoxContainer/VBoxContainer5/VP

var resource_dict:Dictionary[Enums.ResourceType,Label]

func _ready() -> void:
	resource_dict[Enums.ResourceType.CREDITS] = c
	resource_dict[Enums.ResourceType.ORE] = o
	resource_dict[Enums.ResourceType.KNOWLEDGE] = k
	resource_dict[Enums.ResourceType.QIC] = q
	resource_dict[Enums.ResourceType.VP] = vp
func on_resource_change(resource:Dictionary):
	show()
	for res in resource:
		resource_dict[res].text = str(resource[res])
