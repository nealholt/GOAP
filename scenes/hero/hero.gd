class_name Hero extends CharacterBody2D

const SPEED:float = 3000.0

var is_moving:bool = false

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("ui_cancel"):
		get_tree().quit()
	
	
	is_moving = false
	var direction :float = Input.get_axis("ui_left", "ui_right")
	if direction:
		is_moving = true
		velocity.x = direction * SPEED * delta
	else:
		velocity.x = 0.0
	
	direction = Input.get_axis("ui_up", "ui_down")
	if direction:
		is_moving = true
		velocity.y = direction * SPEED * delta
	else:
		velocity.y = 0.0
	
	move_and_slide()
	
	
	# Update ui
	#var state_ui:StateUI = get_tree().get_node_in_group('state_ui')
	get_tree().call_group('state_ui', 'update_state', self)
