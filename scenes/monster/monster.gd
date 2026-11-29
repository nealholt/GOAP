class_name Monster extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D

@export var leash_distance:float = 100.0

const SPEED:float = 20.0

var im_a:String = 'monster' ## What I am, such as "sword" or "potion"
var leash_distance_sqd:float
var home:Vector2
var hero:Hero


func _ready() -> void:
	leash_distance_sqd = leash_distance * leash_distance
	home = global_position
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	# If no hero, move toward home, unless at home, then rest
	if !is_instance_valid(hero):
		if global_position.distance_squared_to(home) < 0.1:
			set_physics_process(false)
		else:
			global_position = global_position.move_toward(home, SPEED*delta)
	# Otherwise chase the hero out to leash distance
	elif global_position.distance_squared_to(home) < leash_distance_sqd:
		global_position = global_position.move_toward(hero.global_position, SPEED*delta)
	# Otherwise, forget the hero
	else:
		hero = null


func die() -> void:
	# Lay down
	sprite.rotation_degrees = -90
	# reparent image
	sprite.reparent(get_parent())
	# Delete the rest of the monster to prevent
	# further interaction with player
	queue_free.call_deferred()


func _on_sensor_body_entered(body: Node2D) -> void:
	hero = body as Hero
	set_physics_process(true)

func get_my_name() -> String:
	return im_a
