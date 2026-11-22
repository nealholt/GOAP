extends Area2D

@onready var left_door: Sprite2D = $LeftDoor
@onready var right_door: Sprite2D = $RightDoor


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group('hero'):
		left_door.texture = load("res://art/Tiles/tile_0034.png")
		right_door.texture = load("res://art/Tiles/tile_0035.png")
