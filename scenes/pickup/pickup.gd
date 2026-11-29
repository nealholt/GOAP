class_name Pickup extends Area2D

@onready var texture_rect: TextureRect = $TextureRect

@export var im_a:String ## What I am, such as "sword" or "potion"
@export var img:Texture2D
@export var offset_when_held:Vector2 = Vector2.ZERO

func _ready() -> void:
	# Set image
	texture_rect.texture = img

func be_grabbed(grabber:Node) -> void:
	monitorable = false
	reparent(grabber)
	position = offset_when_held

func be_dropped() -> void:
	var pos:Vector2 = global_position
	monitorable = true
	var group:Node2D = get_tree().get_nodes_in_group("pickup_group")[0]
	reparent(group)
	position = Vector2.ZERO
	global_position = pos

func get_my_name() -> String:
	return im_a
