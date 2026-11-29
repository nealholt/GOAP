class_name Hero extends CharacterBody2D

@onready var planner: GOAPActionPlanner = $Planner

@onready var sensor: Area2D = $Sensor
@onready var grab_area: Area2D = $GrabArea

@onready var left_hand: Marker2D = $LeftHand
@onready var right_hand: Marker2D = $RightHand

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

const SPEED:float = 3000.0

var is_dead:bool = false
var use_goap:bool = false
var state_str:String = ''

# Random walk START
var heading_deg:float = 0.0 ## Degrees
var rand_turn_limit_deg:float = 30.0 ## Degrees
const RAND_WALK_TIMER:float = 0.3 ## seconds
var rand_walk_countdown:float = 0.0 ## seconds
# Track position. If too long at same position, drop
# rand_walk_countdown to zero.
var previous_position:Vector2 = Vector2.ZERO
# Random walk END


func _physics_process(delta: float) -> void:
	# If dead or not under player controls, let player exit
	# game with escape.
	if is_dead or use_goap:
		if Input.is_action_just_pressed("ui_cancel"):
			get_tree().quit()
		if is_dead:
			return
	
	if Input.is_action_just_pressed("toggle_goap"):
		use_goap = !use_goap
		label.visible = use_goap
	
	if use_goap:
		planner.update(self, delta)
		label.text = planner.get_current_action()
	else:
		player_control(delta)
	move_and_slide()
	
	update_state()


func update_state() -> void:
	state_str = '' # Reset
	
	# If the hero is in motion...
	if !velocity.is_zero_approx():
		append_state('moving')
	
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
	
	# Update state of sensed objects
	for sense:Area2D in sensor.get_overlapping_areas():
		if sense is Pickup:
			append_state('sees_'+(sense as Pickup).im_a)
		elif sense is DoubleDoor:
			append_state('sees_exit')
		else:
			pass
	for sense:Node2D in sensor.get_overlapping_bodies():
		if sense is Monster:
			append_state('sees_monster')
			# If no sword, avoid monster and then seek a way to
			# dispatch it.
			if !state_str.contains('has_sword'):
				# Change the goal
				if !planner.goal_stack.has('dead_monster'):
					planner.goal_stack.push_back('dead_monster')
				if !planner.goal_stack.has('avoid_monster'):
					planner.goal_stack.push_back('avoid_monster')


func append_state(s:String) -> void:
	# Tack on a blank space between state strings
	if state_str != '': state_str += ' '
	# Add the new thing the hero is seeing
	state_str += s


func get_state() -> String:
	return state_str


func drop() -> void:
	# If right hand is full, drop it
	if right_hand.get_child_count() == 1:
		(right_hand.get_child(0) as Pickup).be_dropped()
	# otherwise if left hand is full, drop it
	elif left_hand.get_child_count() == 1:
		(left_hand.get_child(0) as Pickup).be_dropped()


func grab_all() -> void:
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


# Grab the specific pickup, dropping something else if
# needed to free up a hand.
func grab_item(p:Pickup) -> void:
	# If right hand is empty, then pick up into right hand
	if right_hand.get_child_count() == 0:
		p.be_grabbed(right_hand)
	# If left hand is empty, then pick up into left hand
	elif left_hand.get_child_count() == 0:
		p.be_grabbed(left_hand)
	else:
		# Hands are full. Drop from right hand then pick up
		# the new item
		(right_hand.get_child(0) as Pickup).be_dropped()
		p.be_grabbed(right_hand)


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

func player_control(delta:float) -> void:
	# Move with arrow keys
	velocity.x = Input.get_axis("ui_left", "ui_right")
	velocity.y = Input.get_axis("ui_up", "ui_down")
	velocity = velocity.normalized() * SPEED * delta
	
	# Interact
	if Input.is_action_just_pressed("ui_accept"):
		grab_all()
	# Exit / quit game with escape key, but you have
	# to drop all your items first
	if Input.is_action_just_pressed("ui_cancel"):
		if 0 < (right_hand.get_child_count() + left_hand.get_child_count()):
			drop()
		else:
			get_tree().quit()


func random_walk(delta:float) -> void:
	rand_walk_countdown -= delta
	# Update the heading only periodically unless hero
	# is stuck in the same position.
	if rand_walk_countdown <= 0.0 or previous_position.is_equal_approx(global_position):
		heading_deg += randf_range(-rand_turn_limit_deg, rand_turn_limit_deg)
		# Reset
		rand_walk_countdown = RAND_WALK_TIMER
	# Recalculate velocity every frame based on delta
	velocity = Vector2.RIGHT.rotated(deg_to_rad(heading_deg)) * SPEED * delta
	# Track position to reduce likelihood of getting stuck on walls
	previous_position = global_position

# Reflect heading when stuck
func random_walk_v2(delta:float) -> void:
	rand_walk_countdown -= delta
	# Update the heading only periodically
	if rand_walk_countdown <= 0.0:
		heading_deg += randf_range(-rand_turn_limit_deg, rand_turn_limit_deg)
		# Reset
		rand_walk_countdown = RAND_WALK_TIMER
	# If stuck in same position, flip heading 180
	if previous_position.is_equal_approx(global_position):
		heading_deg += 180.0
	# Recalculate velocity every frame based on delta
	velocity = Vector2.RIGHT.rotated(deg_to_rad(heading_deg)) * SPEED * delta
	# Track position to reduce likelihood of getting stuck on walls
	previous_position = global_position

# Only turn left and only do so when you hit a wall
func deterministic_walk(delta:float) -> void:
	# If stuck in same position, turn left 30 degrees.
	if (previous_position - global_position).length_squared() < 0.1:
		heading_deg += 30.0
	# Recalculate velocity every frame based on delta
	velocity = Vector2.RIGHT.rotated(deg_to_rad(heading_deg)) * SPEED * delta
	# Track position to reduce likelihood of getting stuck on walls
	previous_position = global_position

func pickup_item(item_name:String, delta:float) -> GOAPAction.Result:
	# Get item reference
	var target:Pickup
	for sense:Area2D in sensor.get_overlapping_areas():
		if sense is Pickup and item_name == (sense as Pickup).get_my_name():
			target = (sense as Pickup)
	# Check if target is not in sensor range
	if !target:
		return GOAPAction.Result.FAILED
	# If close enough, pick up the item
	if target in grab_area.get_overlapping_areas():
		grab_item(target)
		return GOAPAction.Result.SUCCESS
	# Otherwise, aim velocity toward the item
	goto(target.global_position)
	velocity *= SPEED * delta
	return GOAPAction.Result.IN_PROGRESS


func goto_item(item_name:String, delta:float) -> GOAPAction.Result:
	# Get item reference
	var target:Node2D
	for sense:Area2D in sensor.get_overlapping_areas():
		if sense is Pickup and item_name == (sense as Pickup).get_my_name():
			target = sense
		elif sense is DoubleDoor and item_name == 'exit':
			target = sense
	for sense:Node2D in sensor.get_overlapping_bodies():
		if sense is Monster and item_name == 'monster':
			target = sense
	# Check if target is not in sensor range
	if !target:
		if item_name == 'monster':
			return GOAPAction.Result.SUCCESS
		else:
			return GOAPAction.Result.FAILED
	# Otherwise, aim velocity toward the item
	goto(target.global_position)
	velocity *= SPEED * delta
	return GOAPAction.Result.IN_PROGRESS


func goto(pos:Vector2) -> void:
	velocity = global_position.direction_to(pos)


func flee_item(item_name:String, delta:float) -> GOAPAction.Result:
	# Get item reference
	var target:Node2D
	for sense:Area2D in sensor.get_overlapping_areas():
		if sense is Pickup and item_name == (sense as Pickup).get_my_name():
			target = sense
		elif sense is DoubleDoor and item_name == 'exit':
			target = sense
	for sense:Node2D in sensor.get_overlapping_bodies():
		if sense is Monster and item_name == 'monster':
			target = sense
	# Check if target is not in sensor range
	if !target:
		return GOAPAction.Result.SUCCESS
	# Otherwise, aim velocity toward the item
	flee(target.global_position)
	velocity *= SPEED * delta
	# Set heading in this direction too
	heading_deg = rad_to_deg(velocity.angle())
	return GOAPAction.Result.IN_PROGRESS

func flee(pos:Vector2) -> void:
	velocity = pos.direction_to(global_position)


func act(action:String, delta:float) -> GOAPAction.Result:
	if action.begins_with('find_'):
		#random_walk(delta)
		#random_walk_v2(delta) # reflect off walls
		deterministic_walk(delta) # only turn left
		return GOAPAction.Result.IN_PROGRESS
	
	elif action.begins_with('pickup_'):
		# Get the remainder of the string after the underscore
		var item_name :String = action.split("_")[1]
		return pickup_item(item_name, delta)
	
	elif action.begins_with('goto_'):
		# Get the remainder of the string after the underscore
		var item_name :String = action.split("_")[1]
		return goto_item(item_name, delta)
	
	elif action.begins_with('flee_'):
		# Get the remainder of the string after the underscore
		var item_name :String = action.split("_")[1]
		return flee_item(item_name, delta)
	
	else:
		push_error('GOAPAction "'+action+'" has no associated action.')
		return GOAPAction.Result.FAILED
