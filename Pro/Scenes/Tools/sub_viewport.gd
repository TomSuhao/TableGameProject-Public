extends SubViewport
const DIR = "res://Assets/Images/待处理/"
@onready var polygon_2d: Polygon2D = $Polygon2D

func _ready() -> void:
	save_texture()
func save_texture():
	await get_tree().process_frame
	await get_tree().process_frame
			
	get_texture().get_image().save_png("res://Assets/Images/个人行动/17.png")
func save_textures():
	var dir=  DirAccess.open(DIR)
	var num = 14
	for files in dir.get_files():
		if files.ends_with(".jpg")or files.ends_with(".png"):
			var path = DIR.path_join(files)
			var res = load(path)
			polygon_2d.texture = res
			
			await get_tree().process_frame
			await get_tree().process_frame
			
			get_texture().get_image().save_png("res://Assets/Images/种族矿场收入/"+str(num)+".png")
			
			num += 1
