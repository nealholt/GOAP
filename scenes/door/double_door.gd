class_name DoubleDoor extends Area2D

@onready var left_door: Sprite2D = $LeftDoor
@onready var right_door: Sprite2D = $RightDoor

var im_a:String = 'exit' ## What I am, such as "sword" or "potion"

func _on_area_entered(_area: Area2D) -> void:
	left_door.texture = load("res://art/Tiles/tile_0034.png")
	right_door.texture = load("res://art/Tiles/tile_0035.png")

func get_my_name() -> String:
	return im_a
