class_name Hero extends CharacterBody2D

@onready var sensor: Area2D = $Sensor
@onready var grab_area: Area2D = $GrabArea

@onready var left_hand: Marker2D = $LeftHand
@onready var right_hand: Marker2D = $RightHand

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

const SPEED:float = 3000.0

var is_dead:bool = false

# STATE START
var is_moving:bool = false
var state_str:String = ''
# STATE END


func _physics_process(delta: float) -> void:
	if is_dead:
		if Input.is_action_just_pressed("ui_cancel"):
			get_tree().quit()
		return
	
	# Move with arrow keys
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
	
	
	# Interact
	if Input.is_action_just_pressed("ui_accept"):
		grab()
	# Exit / quit game with escape key, but you have
	# to drop all your items first
	if Input.is_action_just_pressed("ui_cancel"):
		if 0 < (right_hand.get_child_count() + left_hand.get_child_count()):
			drop()
		else:
			get_tree().quit()
	
	
	update_state()


func update_state() -> void:
	state_str = '' # Reset
	
	if is_moving:
		append_state('moving')
	
	# Update state of sensed objects
	for sense:Area2D in sensor.get_overlapping_areas():
		if sense is Pickup:
			append_state('sees_'+(sense as Pickup).im_a)
		else:
			# Could be sensing the door, for example
			pass
			#print('What the hell is going on? ',sense)
	
	# Update state of held objects
	var p:Pickup
	# If left hand is occupied
	if 1 == left_hand.get_child_count():
		p = left_hand.get_child(0)
		append_state('has_'+p.im_a)
	# If right hand is occupied
	if 1 == right_hand.get_child_count():
		p = right_hand.get_child(0)
		append_state('has_'+p.im_a)


func append_state(s:String) -> void:
	# Tack on a blank space between state strings
	if state_str != '': state_str += ' '
	# Add the new thing the hero is seeing
	state_str += s


func drop() -> void:
	# If right hand is full, drop it
	if right_hand.get_child_count() == 1:
		(right_hand.get_child(0) as Pickup).be_dropped()
	# otherwise if left hand is full, drop it
	elif left_hand.get_child_count() == 1:
		(left_hand.get_child(0) as Pickup).be_dropped()


func grab() -> void:
	# Pick up everything you can
	for pickup:Area2D in grab_area.get_overlapping_areas():
		# If right hand is empty, then pick up into right hand
		if right_hand.get_child_count() == 0:
			(pickup as Pickup).be_grabbed(right_hand)
		# If left hand is empty, then pick up into left hand
		elif left_hand.get_child_count() == 0:
			(pickup as Pickup).be_grabbed(left_hand)
		else:
			# Can't grab with hands full
			return

# Currently the monster is the only body that should be
# able to interact with hitbox, so we assume a monster hit us.
func _on_hitbox_body_entered(body: Node2D) -> void:
	if state_str.contains('has_sword'):
		# Monster dies
		(body as Monster).die()
	else:
		# We die
		is_dead = true
		label.text = 'dead'
		label.visible = true
		sprite.rotation_degrees = -90

# Currently the exit dungeon door is the only are that should be
# able to interact with hitbox, so we assume we hit a door.
func _on_hitbox_area_entered(_area: Area2D) -> void:
	label.text = 'winner'
	label.visible = true
