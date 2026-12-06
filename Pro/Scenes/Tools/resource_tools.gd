extends TextureButton
@onready var label: Label = $Label
@export var number:String = "1":
	set(value):
		number = value
		if is_node_ready():
			label.text = number

func _ready() -> void:
	label.text = number
